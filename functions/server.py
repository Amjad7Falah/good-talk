"""Local development server for the companion's AI replies and voice.

Holds the Gemini key, so that the app never does (NFR-3). It answers only this
computer, saves nothing, and logs no sentences or names. The app checks every
sentence for safety before it sends it here, and every reply before it is spoken.

Run:  python functions/server.py
"""

import base64
import json
import os
import pathlib
import queue
import re
import secrets
import struct
import sys
import threading
import time
import urllib.error
import urllib.request
from collections import OrderedDict
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

HERE = pathlib.Path(__file__).parent
PORT = 8787
APP_ORIGINS = {"http://localhost:5000", "http://127.0.0.1:5000"}
GEMINI = "https://generativelanguage.googleapis.com/v1beta/interactions"

# Asked in this order, each time the one before is slow, busy or unusable.
REPLY_MODELS = [
    "gemini-3.5-flash-lite",
    "gemini-3.1-flash-lite",
    "gemini-3.5-flash-lite",
]
# Forces the model to judge every sentence, not only to answer it.
ANSWER_FORMAT = {
    "type": "text",
    "mime_type": "application/json",
    "schema": {
        "type": "object",
        "properties": {
            "kind": {"type": "string", "enum": ["HELP", "STAFF", "CHAT"]},
            "reply": {"type": "string"},
        },
        "required": ["kind", "reply"],
    },
}
# Best first. Each has its own daily limit, only 10 sentences on the free plan, so
# the next one takes over when a limit is reached.
VOICE_MODELS = [
    "gemini-3.8-flash-lite-tts",
    "gemini-3.8-flash-tts",
    "gemini-3.1-flash-tts-preview",
]
# These don't accept instructions about the style.
PLAIN_VOICE_MODELS = {"gemini-3.1-flash-tts-preview"}
VOICE = "Sulafat"
VOICE_STYLE = "warm, calm and unhurried, speaking clearly to an older friend"
SAMPLE_RATE = 24000

# Seconds. The app itself stops waiting after 5.
NEXT_TRY_AFTER = 1.2
REPLY_TIMEOUT = 5
VOICE_TIMEOUT = 4

LANGUAGES = {"he": "Hebrew", "ar": "Arabic"}
CALL_BUTTON = {"he": "קריאה למטפל", "ar": "استدعاء مقدّم الرعاية"}
FORMS = {
    "feminine": "The resident is a woman. Use feminine forms when you address her.",
    "masculine": "The resident is a man. Use masculine forms when you address him.",
}
TOPICS = {
    "past": "a journey to the past",
    "interests": "what the resident likes",
    "listening": "a listening ear, so listen more than you ask",
    "free": "anything",
}


class BadRequest(Exception):
    pass


def read_key():
    key = os.environ.get("GEMINI_API_KEY", "")
    env = HERE / ".env"
    if not key and env.exists():
        for line in env.read_text(encoding="utf-8-sig").splitlines():
            if line.startswith("GEMINI_API_KEY="):
                key = line.split("=", 1)[1].strip().strip("\"'")
    return key


def read_prompt(name):
    text = (HERE / "prompts" / name).read_text(encoding="utf-8")
    return re.sub(r"<!--.*?-->\s*", "", text, flags=re.S)


def ask_gemini(key, body, timeout):
    request = urllib.request.Request(
        GEMINI,
        json.dumps({"store": False, **body}).encode(),
        {"x-goog-api-key": key, "Content-Type": "application/json"},
    )
    return urllib.request.urlopen(request, timeout=timeout)


def text_of(value, longest):
    """A short piece of text on one line."""
    if not isinstance(value, str) or not value.strip() or len(value) > longest:
        raise BadRequest
    return " ".join(value.split())


def list_of(value, longest=60, most=30):
    if not isinstance(value, list) or len(value) > most:
        raise BadRequest
    return [text_of(item, longest) for item in value]


def choice(value, options):
    if not isinstance(value, str) or value not in options:
        raise BadRequest
    return value


def reply_request(data):
    """Turns a request from the app into a request for Gemini."""
    language = choice(data.get("language"), LANGUAGES)
    name = text_of(data.get("name"), 40)
    details = [f"The resident's first name: {name}"]
    details += list_of(data.get("details", []), longest=100)
    avoid = list_of(data.get("avoid", []))
    history = data.get("history", [])
    if not isinstance(history, list) or len(history) > 20:
        raise BadRequest
    steps = []
    for turn in history:
        if not isinstance(turn, dict):
            raise BadRequest
        said_by = choice(turn.get("by"), ("resident", "companion"))
        steps.append(
            {
                "type": "user_input" if said_by == "resident" else "model_output",
                "content": [{"type": "text", "text": text_of(turn.get("text"), 600)}],
            }
        )
    sentence = text_of(data.get("sentence"), 600)
    steps.append({"type": "user_input", "content": [{"type": "text", "text": sentence}]})
    rules = read_prompt("conversation.md").format(
        language=LANGUAGES[language],
        call_button=CALL_BUTTON[language],
        form=FORMS[choice(data.get("form"), FORMS)],
        topic=TOPICS[choice(data.get("topic"), TOPICS)],
        details="\n".join(f"  - {item}" for item in details),
        avoid="\n".join(f"  - {item}" for item in avoid) or "  - (none)",
    )
    return {
        "system_instruction": "\n".join(
            [read_prompt("persona.md"), rules, read_prompt("safety.md")]
        ),
        "input": steps,
        "response_format": ANSWER_FORMAT,
        "generation_config": {"thinking_level": "minimal", "max_output_tokens": 200},
    }


def make_reply(key, data):
    """Returns the first usable answer, or None when there is none.

    Now and then an answer takes many seconds, so the next model is asked while
    the one before may still answer.
    """
    body = reply_request(data)
    answers = queue.Queue()

    def ask(model):
        try:
            answers.put(ask_for_reply(key, {**body, "model": model}))
        except (urllib.error.URLError, OSError, ValueError) as error:
            answers.put(error)

    give_up = time.monotonic() + REPLY_TIMEOUT
    result = None
    waiting = 0
    for number, model in enumerate(REPLY_MODELS, start=1):
        threading.Thread(target=ask, args=(model,), daemon=True).start()
        waiting += 1
        last = number == len(REPLY_MODELS)
        until = give_up if last else time.monotonic() + NEXT_TRY_AFTER
        while waiting:
            try:
                result = answers.get(timeout=max(0, until - time.monotonic()))
            except queue.Empty:
                break
            waiting -= 1
            if isinstance(result, dict):
                return result
    if waiting:
        raise TimeoutError
    if isinstance(result, Exception):
        raise result
    return None


def ask_for_reply(key, body):
    with ask_gemini(key, body, timeout=REPLY_TIMEOUT) as response:
        answer = json.load(response)
    text = "".join(
        part.get("text", "")
        for step in answer.get("steps", [])
        if step.get("type") == "model_output"
        for part in step.get("content", [])
        if part.get("type") == "text"
    )
    return read_answer(text)


def read_answer(text):
    """An answer that doesn't say what the sentence was can't be trusted."""
    answer = json.loads(text)
    kind = str(answer.get("kind", "")).lower() if isinstance(answer, dict) else ""
    if kind not in ("help", "staff", "chat"):
        return None
    reply = answer.get("reply")
    if kind != "chat":
        return {"kind": kind, "reply": ""}
    return {"kind": kind, "reply": reply.strip()} if isinstance(reply, str) else None


def speak(key, model, text):
    """Yields pieces of sound as soon as Gemini has them."""
    content = {"type": "text", "text": text}
    if model not in PLAIN_VOICE_MODELS:
        content["annotations"] = [{"type": "speech_metadata", "style": VOICE_STYLE}]
    body = {
        "model": model,
        "stream": True,
        "input": [
            {
                "type": "user_input",
                "content": [content],
            }
        ],
        "response_format": {"type": "audio"},
        "generation_config": {"speech_config": [{"voice": VOICE}]},
    }
    with ask_gemini(key, body, timeout=VOICE_TIMEOUT) as response:
        for line in response:
            if not line.startswith(b"data:") or b"[DONE]" in line:
                continue
            delta = json.loads(line[5:]).get("delta") or {}
            if delta.get("type") == "audio":
                yield base64.b64decode(delta["data"])


class Voices:
    """Remembers which voice models reached their limit, and until when."""

    def __init__(self):
        self._back_at = {}

    def available(self):
        now = time.time()
        return [m for m in VOICE_MODELS if self._back_at.get(m, 0) <= now]

    def rest(self, model, seconds):
        self._back_at[model] = time.time() + seconds

    def start(self, key, text):
        """Returns the first piece of sound, and the pieces still to come."""
        problem_found = None
        for model in self.available():
            pieces = speak(key, model, text)
            try:
                first = next(pieces, None)
            except TimeoutError:
                raise  # The app won't wait for another model.
            except (urllib.error.URLError, OSError, ValueError) as error:
                problem_found = error
                if isinstance(error, urllib.error.HTTPError) and error.code == 429:
                    wait = error.headers.get("Retry-After", "")
                    self.rest(model, int(wait) if wait.isdigit() else 60)
                continue
            if first:
                return first, pieces
        raise problem_found or OSError("no voice available")


def wav_header():
    """For sound whose length isn't known yet: the sizes are the largest allowed."""
    return (
        b"RIFF" + struct.pack("<I", 0xFFFFFFFF) + b"WAVEfmt "
        + struct.pack("<IHHIIHH", 16, 1, 1, SAMPLE_RATE, SAMPLE_RATE * 2, 2, 16)
        + b"data" + struct.pack("<I", 0xFFFFFFFF)
    )


class Waiting:
    """Sentences waiting to be fetched as sound, and the sound of recent ones.

    Kept in memory only, and forgotten when the server stops.
    """

    def __init__(self):
        self._lock = threading.Lock()
        self._texts = OrderedDict()
        self._sounds = OrderedDict()

    def add(self, text):
        ticket = secrets.token_urlsafe(16)
        with self._lock:
            self._texts[ticket] = text
            while len(self._texts) > 50:
                self._texts.popitem(last=False)
        return ticket

    def text(self, ticket):
        with self._lock:
            return self._texts.get(ticket)

    def sound(self, text):
        with self._lock:
            return self._sounds.get(text)

    def remember(self, text, sound):
        with self._lock:
            self._sounds[text] = sound
            while len(self._sounds) > 50:
                self._sounds.popitem(last=False)


class Handler(BaseHTTPRequestHandler):
    key = ""
    waiting = Waiting()
    voices = Voices()

    def log_message(self, *_):
        pass  # The default log has addresses; nothing here needs it.

    def note(self, event):
        print(time.strftime("%H:%M:%S"), event, flush=True)

    def allowed(self):
        """Only the app, on this computer. Other websites are refused."""
        host = self.headers.get("Host", "")
        return (
            self.headers.get("Origin") in APP_ORIGINS
            and host in (f"localhost:{PORT}", f"127.0.0.1:{PORT}")
        )

    def start(self, status, kind=None, length=None):
        self.send_response(status)
        if self.headers.get("Origin") in APP_ORIGINS:
            self.send_header("Access-Control-Allow-Origin", self.headers["Origin"])
            self.send_header("Access-Control-Allow-Methods", "GET, POST")
            self.send_header("Access-Control-Allow-Headers", "Content-Type")
            self.send_header("Access-Control-Max-Age", "600")
        self.send_header("Vary", "Origin")
        self.send_header("Cache-Control", "no-store")
        if kind:
            self.send_header("Content-Type", kind)
        if length is not None:
            self.send_header("Content-Length", str(length))
        self.end_headers()

    def send_json(self, status, data):
        body = json.dumps(data, ensure_ascii=False).encode()
        self.start(status, "application/json; charset=utf-8", len(body))
        self.wfile.write(body)

    def do_OPTIONS(self):
        self.start(204 if self.allowed() else 403, length=0)

    def do_POST(self):
        if not self.allowed():
            return self.send_json(403, {"error": "not allowed"})
        try:
            size = int(self.headers.get("Content-Length") or 0)
            if not 0 < size <= 40_000:
                raise BadRequest
            data = json.loads(self.rfile.read(size))
            if not isinstance(data, dict):
                raise BadRequest
            if self.path == "/reply":
                started = time.monotonic()
                answer = make_reply(self.key, data)
                self.note(f"reply {time.monotonic() - started:.1f}s")
                if answer is None:
                    return self.send_json(502, {"error": "unusable answer"})
                return self.send_json(200, answer)
            if self.path == "/voice":
                text = text_of(data.get("text"), 400)
                if not self.voices.available() and not self.waiting.sound(text):
                    return self.send_json(503, {"error": "limit reached"})
                ticket = self.waiting.add(text)
                return self.send_json(200, {"id": ticket})
            self.send_json(404, {"error": "not found"})
        except (BadRequest, ValueError):
            self.send_json(400, {"error": "bad request"})
        except TimeoutError:
            self.note("reply failed: too slow")
            self.send_json(504, {"error": "too slow"})
        except (urllib.error.URLError, OSError) as error:
            self.note(f"reply failed: {problem(error)}")
            self.send_json(503, {"error": "unavailable"})

    def do_GET(self):
        if not self.allowed():
            return self.send_json(403, {"error": "not allowed"})
        text = self.waiting.text(self.path.removeprefix("/voice/"))
        if not self.path.startswith("/voice/") or text is None:
            return self.send_json(404, {"error": "not found"})
        sound = self.waiting.sound(text)
        if sound:
            self.start(200, "audio/wav", len(sound))
            return self.write(sound)
        self.stream(text)

    def stream(self, text):
        started = time.monotonic()
        try:
            first, pieces = self.voices.start(self.key, text)
        except (urllib.error.URLError, OSError, ValueError) as error:
            self.note(f"voice failed: {problem(error)}")
            return self.send_json(503, {"error": "unavailable"})
        self.note(f"voice began after {time.monotonic() - started:.1f}s")
        self.start(200, "audio/wav")
        sound = bytearray(first)
        try:
            listening = self.write(wav_header() + first)
            for piece in pieces:
                sound += piece
                if listening:
                    listening = self.write(piece)
        except (urllib.error.URLError, OSError, ValueError) as error:
            return self.note(f"voice stopped early: {problem(error)}")
        header = bytearray(wav_header())
        struct.pack_into("<I", header, 4, 36 + len(sound))
        struct.pack_into("<I", header, 40, len(sound))
        self.waiting.remember(text, bytes(header + sound))

    def write(self, data):
        """Returns False when the app stopped listening."""
        try:
            self.wfile.write(data)
            return True
        except OSError:
            return False


def problem(error):
    """The kind of error only: messages from outside could repeat a sentence."""
    if isinstance(error, urllib.error.HTTPError):
        return "daily or minute limit reached" if error.code == 429 else error.code
    return type(error).__name__


def main():
    Handler.key = read_key()
    if not Handler.key:
        sys.exit(
            "No key. Copy functions/.env.example to functions/.env and add one.\n"
            "The app also works without this server, with prepared replies."
        )
    print(f"AI server ready on http://localhost:{PORT} (Ctrl+C to stop)", flush=True)
    try:
        ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
