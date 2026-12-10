"""Build the illustrated indigo cloud sea and crescent-moon sky for Star Tide."""

from build_phase4_sky import ROOT, night_face, write_sky


def cloud_sea(x, y, z, stars):
    return night_face(x, y, z, stars)[0]


if __name__ == "__main__":
    write_sky(cloud_sea, 22105, ROOT / "runtime/cloud_sea_cubemap.lua", "tools/build_phase5_sky.py")
