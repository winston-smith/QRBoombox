
#!/usr/bin/env python3

import argparse
import base64
import hashlib
from pathlib import Path
from urllib.parse import quote

import cbor2
import qrcode


# Basis-URL für herunterladbare Audiopacks
PACK_BASE_URL = "https://www.example.com/qrboombox/"


def calculate_checksum(path: Path) -> str:
    """SHA-256 checksum truncated to 16 bytes, Base64URL encoded."""
    sha256 = hashlib.sha256()

    with path.open("rb") as file:
        for chunk in iter(lambda: file.read(65536), b""):
            sha256.update(chunk)

    checksum = sha256.digest()[:16]

    return base64.urlsafe_b64encode(checksum).decode("ascii").rstrip("=")


def encode_payload(data: dict) -> str:
    """Encode data as CBOR and then Base64URL without padding."""
    cbor = cbor2.dumps(data)

    return base64.urlsafe_b64encode(cbor).decode("ascii").rstrip("=")


def create_qr(pack_file: Path, password: str, output: Path) -> None:
    if not pack_file.is_file():
        raise FileNotFoundError(f"Pack file not found: {pack_file}")

    if pack_file.suffix.lower() != ".qrj":
        raise ValueError("Input file must have the .qrj extension")

    # URL of the downloadable pack
    filename = quote(pack_file.name)
    url = PACK_BASE_URL.rstrip("/") + "/" + filename

    # Checksum of the complete pack file
    checksum = calculate_checksum(pack_file)

    # Data stored in the CBOR payload
    data = {
        "url": url,
        "checksum": checksum,
        "pw": password,
    }

    payload = encode_payload(data)

    qr_content = f"qrboombox://pack?v=1&d={payload}"

    # Generate QR code
    qr = qrcode.QRCode(
        version=None,
        error_correction=qrcode.constants.ERROR_CORRECT_M,
        box_size=10,
        border=4,
    )

    qr.add_data(qr_content)
    qr.make(fit=True)

    image = qr.make_image(fill_color="black", back_color="white")
    image.save(output)

    print(f"QR code written to: {output}")
    print(f"Pack URL: {url}")
    print(f"Checksum: {checksum}")
    print(f"QR content length: {len(qr_content)} characters")


def main():
    parser = argparse.ArgumentParser(
        description="Generate a QRJukebox pack QR code"
    )

    parser.add_argument(
        "pack_file",
        type=Path,
        help="Path to the .qrj audio pack",
    )

    parser.add_argument(
        "password",
        help="Password for the audio pack",
    )

    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        help="Output PNG file (default: <packname>.png)",
    )

    args = parser.parse_args()

    output = args.output or args.pack_file.with_suffix(".png")

    create_qr(args.pack_file, args.password, output)


if __name__ == "__main__":
    main()

