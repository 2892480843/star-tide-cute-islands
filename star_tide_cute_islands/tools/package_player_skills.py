"""Bundle the skill bar and available project WAVs for the editor."""

import argparse
from base64 import b64encode
from pathlib import Path
import re
import struct
import wave

from package_expansion_e3 import COMMON, block, imports, module_body, read
from package_lantern_workshop import ROOT, TOY_FONT


def audio_candidates(root):
    manifest = read(root / "config/asset_manifest.lua")
    block_match = re.search(r"^local skill_audio_paths = \{\n(.*?)^\}", manifest, re.M | re.S)
    if not block_match:
        raise ValueError("Missing skill_audio_paths in asset_manifest.lua")
    paths = dict(re.findall(r'^\s*(\w+) = "([^"]+)",\s*$', block_match[1], re.M))
    audio_root = root / "art/audio"
    by_stem = {}
    for path in sorted(audio_root.rglob("*")):
        if path.is_file() and path.suffix.casefold() == ".wav":
            by_stem.setdefault(path.stem.casefold(), []).append(path)
    for slot, relative in paths.items():
        declared = root / relative
        exact = by_stem.get(slot.casefold(), [])
        legacy = by_stem.get(declared.stem.casefold(), [])
        choices = [audio_root / "magic_skills" / f"{slot}.wav"]
        if len(exact) == 1:
            choices.extend(exact)
        choices.append(declared)
        if len(legacy) == 1:
            choices.extend(legacy)
        yield slot, dict.fromkeys(choices)


def read_pcm(path):
    with wave.open(str(path), "rb") as wav:
        channels = wav.getnchannels()
        if channels not in (1, 2) or wav.getsampwidth() != 2 or wav.getcomptype() != "NONE":
            raise ValueError("Expected mono or stereo signed 16-bit PCM")
        frames, rate = wav.getnframes(), wav.getframerate()
        data = wav.readframes(frames)
        if frames == 0 or len(data) != frames * channels * 2:
            raise ValueError("Incomplete audio samples")
    if channels == 2:
        data = b"".join(struct.pack("<h", (left + right) // 2)
                        for left, right in struct.iter_unpack("<hh", data))
    return frames, rate, data


def scan_audio(root=ROOT):
    for slot, candidates in audio_candidates(root):
        for path in candidates:
            if not path.is_file():
                continue
            try:
                frames, rate, data = read_pcm(path)
            except (OSError, ValueError, EOFError, wave.Error) as exc:
                print(f"Skipping {path}: {exc}")
                continue
            yield slot, path, frames, rate, data
            break


def bundle_audio():
    sections = ["return {"]
    for slot, _, frames, rate, data in scan_audio():
        encoded = b64encode(data).decode("ascii")
        # Canonical slot IDs keep Lua string literals independent of the file name.
        sections.extend([
            f"    {slot} = {{",
            f'        name = "{slot}", frames = {frames}, rate = {rate},',
            "        data = {",
        ])
        sections.extend(f'            "{encoded[i:i + 112]}",' for i in range(0, len(encoded), 112))
        sections.extend(["        },", "    },"])
    return "\n".join([*sections, "}"])


def package(output, font):
    declarations, host = read(ROOT / "runtime/player_skills.lua").split("\n\n", 1)
    skills_source = ROOT / "modules/player_skills.lua"
    chars = set(" 0123456789?") | {char for char in read(skills_source) if ord(char)>127}
    dependencies = (
        *COMMON,
        ("modules.player_skills", skills_source, "PlayerSkills"),
        ("runtime.skill_audio", ROOT / "runtime/skill_audio.lua", "SkillMixer"),
    )
    symbols = {module: symbol for module, _, symbol in dependencies}
    symbols["runtime.player_skill_pcm"] = "PlayerSkillPCM"
    sections = [declarations, "", block("PlayerSkillPCM", bundle_audio())]
    for name, path, symbol in dependencies:
        source = imports(module_body(name, path, chars, font, include_icons=True), symbols)
        sections.append(block(symbol, source))
    sections.append(imports(host, symbols))
    output.write_text("\n".join(sections), encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--font", type=Path, default=TOY_FONT)
    args = parser.parse_args()
    package(args.output, args.font)


if __name__ == "__main__":
    main()
