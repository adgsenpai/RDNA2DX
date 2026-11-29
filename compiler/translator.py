from .decoder import decode
from .hlsl_generator import generate


def translate(blob: bytes, metadata: dict) -> str:
    return generate(decode(blob),metadata)
