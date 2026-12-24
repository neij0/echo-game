"""Makes the strand map of the soft skin's fine fuzz (shaders/soft_skin.gdshaderinc).

    py tools/make_fuzz_strands.py

A tile of thousands of tiny tapered strokes lying along v (the way the fur
runs), computed from the numbers below: no picture is read or copied. It
repeats in both directions without a seam. Red = how much a strand stands out,
green = which way its side leans (across, u); both average to exactly the
middle value, so the tile vanishes into the plain skin when it gets too small
to see (its mipmaps go to "nothing", never to a darker or lighter skin).
"""
import struct
import zlib
from pathlib import Path

import numpy as np

SIZE = 512
SEED = 4242
# A layer: strokes per tile, width and length in pixels (one tile is
# CharacterModel.skin_fuzz_tile: 0.034 x 0.068 m), the most a stroke turns away
# from v (degrees), share of the layer.
LAYERS = [
    (15000, 1.9, 13.0, 9.0, 1.0),
    (2600, 5.0, 30.0, 6.0, 0.42),
]
ANGLES = 7
OUTPUT = Path(__file__).resolve().parent.parent / "assets/textures/skin/fuzz_strands.png"


def stroke(width: float, length: float, angle: float) -> np.ndarray:
    """One stroke round pixel (0, 0): thick at its root, thin at its tip."""
    axis = (np.arange(SIZE) + SIZE // 2) % SIZE - SIZE // 2
    x, y = np.meshgrid(axis, axis)
    turn = np.deg2rad(angle)
    # The tile is twice as long as wide: a pixel of v is two of u.
    across = x * np.cos(turn) - 2.0 * y * np.sin(turn)
    along = (x * np.sin(turn) / 2.0 + y * np.cos(turn)) / length
    thick = width * np.clip(0.75 - along * 0.6, 0.3, 1.2)
    return np.exp(-0.5 * (across / thick) ** 2 * 4.0) * np.exp(-0.5 * (along * 4.0) ** 2)


def main() -> None:
    random = np.random.default_rng(SEED)
    height = np.zeros((SIZE, SIZE))
    for count, width, length, spread, share in LAYERS:
        layer = np.zeros((SIZE, SIZE))
        for angle in np.linspace(-spread, spread, ANGLES):
            roots = np.zeros((SIZE, SIZE))
            places = random.integers(0, SIZE, size=(count // ANGLES, 2))
            np.add.at(roots, (places[:, 0], places[:, 1]), random.uniform(0.35, 1.0, count // ANGLES))
            layer += np.fft.irfft2(np.fft.rfft2(roots) * np.fft.rfft2(stroke(width, length, angle)), s=(SIZE, SIZE))
        layer -= layer.mean()
        height += share * layer / layer.std()
    lean = np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)
    channels = []
    for values in (height, lean):
        values = np.tanh((values - values.mean()) / values.std() * 0.55)
        values -= values.mean()
        channels.append(np.clip(np.round(128.0 + 127.0 * values / np.abs(values).max()), 0, 255).astype(np.uint8))
    pixels = np.dstack([channels[0], channels[1], np.full((SIZE, SIZE), 128, np.uint8)])
    rows = b"".join(b"\0" + pixels[row].tobytes() for row in range(SIZE))

    def chunk(kind: bytes, data: bytes) -> bytes:
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_bytes(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0))
                       + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))
    print(f"{OUTPUT.name}: mean {pixels[..., 0].mean():.2f} / {pixels[..., 1].mean():.2f}, "
          f"spread {pixels[..., 0].std():.1f} / {pixels[..., 1].std():.1f}")


if __name__ == "__main__":
    main()
