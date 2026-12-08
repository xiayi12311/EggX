"""由做蛋工坊 2.0 生成：把材质实例的父级换成单面/双面中继材质。"""
import json

import unreal_engine as ue
from unreal_engine.classes import MaterialInstanceConstant
from toolset_proxy import ToolsetProxy

TARGETS = json.loads('[{"path": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L0/MI_defaultMat.MI_defaultMat", "parent": "/Game/UGC/Materials/MaterialIRelay/M_UGC_PBR_Base/MR_UGC_PBR_1T_Op_None_2S.MR_UGC_PBR_1T_Op_None_2S"}, {"path": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L1/MI_defaultMat.MI_defaultMat", "parent": "/Game/UGC/Materials/MaterialIRelay/M_UGC_PBR_Base/MR_UGC_PBR_1T_Op_None_2S.MR_UGC_PBR_1T_Op_None_2S"}, {"path": "/Test/Asset/Mesh/EggStudio/BP_EggShell/1342/L2/MI_defaultMat.MI_defaultMat", "parent": "/Game/UGC/Materials/MaterialIRelay/M_UGC_PBR_Base/MR_UGC_PBR_1T_Op_None_2S.MR_UGC_PBR_1T_Op_None_2S"}]')

ts = ToolsetProxy("ObjectToolset")
res = []
for t in TARGETS:
    mi = None
    try:
        mi = ue.load_object(MaterialInstanceConstant, t["path"])
    except Exception as e:
        res.append({"path": t["path"], "ok": False, "why": "材质不存在：" + str(e).splitlines()[0][:80]})
        continue
    if mi is None:
        res.append({"path": t["path"], "ok": False, "why": "材质资产不存在"})
        continue
    try:
        ts.SetProperties(InstancePath=mi.get_path_name(),
                         ValuesJson=json.dumps({"Parent": t["parent"]}))
        mi.save_package()
        res.append({"path": t["path"], "ok": True, "parent": t["parent"]})
    except Exception as e:
        res.append({"path": t["path"], "ok": False, "why": str(e)[:120]})
print("EGG_MAT", json.dumps(res, ensure_ascii=False))
__askq_result = {"results": res}
