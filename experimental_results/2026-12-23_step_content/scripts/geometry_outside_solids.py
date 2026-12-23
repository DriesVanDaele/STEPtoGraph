import glob, json, sys
from OCP.STEPControl import STEPControl_Reader
from OCP.GProp import GProp_GProps
from OCP.BRepGProp import BRepGProp
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_SOLID, TopAbs_SHELL, TopAbs_FACE
def count(s, kind, avoid=None):
    e = TopExp_Explorer(s, kind, avoid) if avoid else TopExp_Explorer(s, kind); n = 0
    while e.More(): n += 1; e.Next()
    return n
for f in sys.argv[1:]:
    r = STEPControl_Reader(); r.ReadFile(f)
    if r.NbRootsForTransfer() == 0: print(f.split("/")[-1], "no roots"); continue
    r.TransferRoots(); s = r.OneShape()
    sol = 0.0; e = TopExp_Explorer(s, TopAbs_SOLID)
    while e.More():
        g = GProp_GProps(); BRepGProp.VolumeProperties_s(e.Current(), g); sol += g.Mass(); e.Next()
    g = GProp_GProps(); BRepGProp.VolumeProperties_s(s, g)
    free_faces = count(s, TopAbs_FACE, TopAbs_SOLID)
    if free_faces or abs(g.Mass() - sol) > 1e-6 * max(sol, 1):
        print(f.split("/")[-1][:40], "solids", count(s, TopAbs_SOLID), "faces in solids", count(s, TopAbs_FACE) - free_faces, "faces outside solids", free_faces, "vol all", round(g.Mass()), "vol solids", round(sol))
