"""由做蛋工坊 2.0 生成：把碎片网格挂到蓝图的 StaticMeshComponent 上。"""
import json
import time

import unreal_engine as ue
from unreal_engine.classes import Blueprint, StaticMeshComponent
from toolset_proxy import ToolsetProxy

BP_PATH = '/Test/Asset/Blueprint/Prefabs/LevelEntities/BP_EggShell.BP_EggShell'
PREFIX = 'Shell'
N = 80
LAYERS = json.loads('[{"dir": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L0", "mat": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L0/MI_defaultMat.MI_defaultMat"}, {"dir": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L1", "mat": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L1/MI_defaultMat.MI_defaultMat"}, {"dir": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L2", "mat": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L2/MI_defaultMat.MI_defaultMat"}]')

bp = ue.load_object(Blueprint, BP_PATH)
ts = ToolsetProxy("ObjectToolset")
comps = {c.get_name(): c for c in ue.get_blueprint_components(bp)}
added = 0
t0 = time.time()
for layer, cfg in enumerate(LAYERS):
    mesh_dir = cfg["dir"]
    mat = cfg["mat"]
    for i in range(N):
        name = "%s_l%02d_s%03d" % (PREFIX, layer, i)
        gen = name + "_GEN_VARIABLE"
        comp = comps.get(gen)
        if comp is None:
            comp = ue.add_component_to_blueprint(bp, StaticMeshComponent, name)
            comps[gen] = comp
            added += 1
        if comp is None:
            continue
        mesh = "%s/EggShards_Shard_s%03d.EggShards_Shard_s%03d" % (mesh_dir, i, i)
        vals = {"StaticMesh": mesh, "RelativeScale3D": {"X": 1.0, "Y": 1.0, "Z": 1.0}}
        if mat:
            vals["OverrideMaterials"] = [mat]
        ts.SetProperties(InstancePath=comp.get_path_name(), ValuesJson=json.dumps(vals))

# 新建的蓝图里 add_component_to_blueprint 只登记 AllNodes、不挂进 RootNodes/ChildNodes，
# 直接编译会把组件丢掉（见 ugc-engine-facts.md 第 10 节）：这里把没进链的节点挂到根节点下
try:
    scs = bp.get_property("SimpleConstructionScript")
    roots = scs.get_property("RootNodes")
    allnodes = scs.get_property("AllNodes")
    reach = set()
    for n in roots:
        reach.add(n.get_name())
        for c in n.get_property("ChildNodes"):
            reach.add(c.get_name())
    orphan = [n for n in allnodes if n.get_name() not in reach]
    if orphan:
        kids = roots[0].get_property("ChildNodes") if len(roots) else None
        for n in orphan:
            if kids is not None:
                kids.append(n)
            else:
                roots.append(n)
        print("EGG_BIND reparent=%d roots=%d" % (len(orphan), len(roots)))
except Exception as e:
    print("EGG_BIND scs_fix_skipped:", str(e)[:140])

ue.compile_blueprint(bp)
bp.save_package()
print("EGG_BIND added=%d total=%d %.1fs" % (added, N * len(LAYERS), time.time() - t0))
