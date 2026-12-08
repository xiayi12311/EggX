# 待维护�?�录（含"动手"且改动代�?/资产的轮次落地，维护完删除本条并留痕�? pending-archive.md�?

- **bdf9ff27#1**�?2026-12-03）：蛋壳做�?�层�?3 层同心壳�?+ 测试2 按钮生成�?�?蛋�??
  - 文件·符号：`Script/Blueprint/BP_WallShell.lua` —�?? `PeeledBits` �? 48 位扩�? 48×3 位（`BP_WallShell.BitIndex(layer, idx)`），新�?? `SpawnInnerLayers` / `GetInnerEggs` / `DisableHitBox` / `GetPeelLayer` / `PeelChunkVisual` / `HideChunkLocal`，`ApplyHit` / `PeelOneLocal` / `RefreshPeeled` 改为按层推进；`Script/UI/WBP_Test1_2.lua` —�?? 新�?? `SpawnEgg`（本地玩家前方生成蛋）�??
  - 待办：PIE 实测核�?�三件事：①内层蛋（缩放 0.9 / 0.81）在客户�?�?见且与�?�层蛋挂接成�? ②�?�户�? `UGCActorComponentUtility.GetAttachedActors` 能取到内层蛋（决定内层能否�??剥） ③�?�层剥落与掉落表现�?�确；实测结论回写本条（API 结�?�若属跨项目事实，另�? `engine-api/verified.md`）�??
  - 备注：`PeelNextChunk` �?改动前就无人调用的旧函数，本�?�?动�??

- **5935be12#1**�?2026-12-04）：�? `BP_WallShell` 无限递归 spawn（PIE �?直黑屏的根因）�??
  - 文件·符号：`Script/Blueprint/BP_WallShell.lua` —�?? 新�?�模块级 `SpawnDepth`，`SpawnInnerLayers` 进出�? ±1，`ReceiveBeginPlay` 的加层守�?由�?�`GetActorScale3D().X >= 0.99` 且无父物」改�? `SpawnDepth == 0`�?
  - API·行为：`UGCActorComponentUtility.SpawnActor` 会先同�?�执行新蛋的 `ReceiveBeginPlay`、返回后才由调用�? `AttachToActor`—�?�生成瞬间缩放与父物都�?�不到，靠这两个量做「我�?不是内层蛋�?�的判据必然失效（实测：DS 生成 13076 �?蛋�?�`C stack overflow` 12865 次，客户�?握手超时 1207 次＝黑屏）�??
  - �?复后实测：DS 0 �? Lua 异常�?6 �?外层蛋各�? 2 层（0.9 / 0.81）共 12 �?内层蛋；客户�? 0 次握手超时�?�成�? Possess `UGCPlayerPawn_C_0`，画面�?�常进游戏�??
  - 待办：上�? `bdf9ff27#1` �? ①②�?（内层蛋�?�?/挂接、`GetAttachedActors` 取内层�?��?�层剥落表现）仍�?验证�?

- **bdf9ff27#2**�?2026-12-04）：攻击命中掉落（命�?�?里掉�?里）�?
  - 文件·符号：`Script/Blueprint/BP_WallShell.lua` —�?? `ReceiveBeginPlay` �?壳片�? `SetCollisionEnabled(0)` 改为 `SetCollisionEnabled(1)`（QueryOnly，模�? profile �? `BlockAllDynamic`）；新�?? `BP_WallShell.ChunkIndexFromComponent`（按组件�? `Shell_r%02d_c%02d` 解格子号）；`ApplyHit(HitLocation, HitNormal, HitComponent)` 改为「有父物→转发根蛋�?��?�改�? `HasAuthority()` 取代 `UGCGameSystem.IsServer()`」�?�优先按 HitComponent 定位，�??回球�? `LocateChunk`」；`ReceivePointDamage` / `BP_PreTakeDamage` 传入 HitComponent；�?�片寿命结束隐藏时补 `SetCollisionEnabled(0)`�?
  - 根因（已核实）：`HitBox` �? `BodyInstance.CollisionProfileName = OverlapAllDynamic`（只重叠不阻挡）�?48 �?壳片模板虽是 `BlockAllDynamic` 但运行时�? `SetCollisionEnabled(0)` 关掉—�?�蛋整个不可命中，全部历史日志无�?�? `WALL_HIT`�?
  - 待办：PIE 实测—�?�开�?/近战打蛋应打�? `WALL_HIT dmg=` 并掉落命�?的那�?片（多层逐层推进）；壳片挡查询后玩�?�会�?蛋挡住（若不想挡人，改只�? Visibility 通道）�?�测�?2 生成的蛋�?�?客户�?对象，DS 侧�?�器命中不生效，�?否加 C2S 生成 RPC 待用户定�?

- **bdf9ff27#3**�?2026-12-04）：�?「拳�?/攻击命中不掉落�?��?��?�`math.atan2` 崩溃 + 距�?�不足�??
  - 文件·符号：`Script/Blueprint/BP_WallShell.lua` —�?? `LocateChunk` �? `math.atan2` 改为 `(math.atan2 or math.atan)(ly, lx)`，并把命�?向量先归�?化（原实现按 `EGG_H` �?除，非壳面点会失真）；`ProbeHitPoint` 改为直接返回攻击者坐标（�? `LocateChunk` 归一化得方向）；`BP_PreTakeDamage` 删掉盲�?? `DamageEvent.HitInfo`（普�? `FDamageEvent` 无�?�属性，会抛引擎�? LuaException 并标�? `CallUfaFunction Failed`）；`ApplyHit` 增加 `s.bPeeledThisFrame` �?帧去重，`ReceiveTick` �?头清零�??
  - API·行为（实测）：本引擎 Lua �? **5.3**，`math.atan2 = nil`，`math.atan(y, x)` 两参�?�?（`atan(1,1)=0.785`）；`BP_PreTakeDamage` 会�?? `UGCGameSystem.ApplyDamage` 触发；带 `HitComponent` �? `ApplyHit` �?正常剥落（`PeeledBits` �? `1` �?头），不带组件走 `LocateChunk` 则必然崩�? atan2�?
  - 现象定位：玩�? (21453,28756,190) �? Demo �? (21730,28740,692) �?�? 573cm（壳面约 2.7m），拳头够不到，整场日志�? `WALL_HIT`�?
  - 待办�?**�?重载�? DS 无效**（`reloadlua` �? DS 仍跑旧代码，`[V1] locOk=false ... atan2`），�?重启 PIE 才能验证；验证点 = 贴到壳面 2m 内出拳应掉落命中的那�?片�?�且�? LuaException�?

- **bdf9ff27#4**�?2026-12-04）：拳击真�?�能打掉蛋壳（改用�?�色状�?�兜底）+ �? DS 掉线�?
  - 文件·符号：`Script/Blueprint/BP_WallShell.lua` —�?? 新�?? `TryPeelByMelee(DeltaTime)`（`ReceiveTick` 里仅权威�?、非内层蛋调�?）：�? `UGCPlayerPawnSystem.HasPawnState(pawn, EPawnState.MeleeAttack)` �?测玩家进入近战状态，上升�? + `ATTACK_REACH=260cm` + `ATTACK_COOLDOWN=0.4s` 去重，按玩�?�方位调�? `ApplyHit`，从而实现�?�朝�?打就掉哪�?格�?�；常量 `ATTACK_REACH` / `ATTACK_COOLDOWN` �?顶；`ReceiveBeginPlay` 里壳片追�? `bCanEverAffectNavigation = false`（pcall 包裹），并把 `HitBox` �? `SetBoxExtent(500,500,500)` + 相�?�位�? (0,0,500) 铺满整�?�蛋�?
  - 根因（实测日志）：拳击技�? `Skill_Punch_Fist_bp_C` 的伤害走 `UAESkillAction_TakeDamage`，DS �? `DEBUG===>>>SkillAction_TakeDamage PickTargets Failed!`—�?��?�动作按�?标挑选器选目标，蛋（AActor 类）永远选不�?，所以伤害链�?根本不触发；`BP_PreTakeDamage`/`ReceivePointDamage` 再好也收不到�?
  - 另一�?根因（掉线）：壳片开�?碰撞�? DS 为每�?壳片 `Create nav collision`�?48×N 条），�?�成�?动期卡顿、�?�户�? 2 分钟�? `NoPacketTimeOut` 掉线并弹「竞赛服务器响应超时」；关掉 `bCanEverAffectNavigation` �? nav 警告降为 0、�?�户�? 0 次超时�??
  - 实测（PIE，强制授权后由助手驱�?）：站到蛋壳前连�? 8 拳，蛋壳按玩家方位�?�块掉落、露出内缩台阶（多层），DS 0 �? LuaException；`PickTargets Failed` 每�?�拳头仍会打印（属技能自�?日志，不影响掉落）�??
  - 备注：`math.atan2` �? Lua 5.3 不存�?；`EPawnState.MeleeAttack` �?「出拳中」的�?�?�?靠信号；`UGCPersistEffectSystem.PickTargets` 的挑�?标只认�?�色类�??

- **bdf9ff27#5**�?2026-12-04）：拳击「看�?打哪�?+ 验证任意方位都生�? + 「蛋做成�?攻击�?标�?�可行�?�结论�??
  - 文件·符号：`Script/Blueprint/BP_WallShell.lua` —�?? `TryPeelByMelee` 的命�?点由「玩家所在方位�?�改为�?��?�色朝向射线与蛋球（半径 `EGG_H`）的�?近交点�?�（`t>0 �? t <= ATTACK_REACH+100`），射线打不到时仍�??回玩家方位；`ApplyHit` 成功剥�?�时打印 `SHELL_PEEL idx=<格子> layer=<�?>`（替代原先每帧刷屏的 `SHELL_MELEE` 调试输出）�??
  - 实测：站在蛋正面出拳 �? `SHELL_PEEL idx=37 layer=1`；传送到蛋背�?（X=22300）再出拳 �? `SHELL_PEEL idx=33 layer=1`（不同格子），证明换边打会掉那一�?�?
  - **「�?�蛋成为引擎�?攻击�?标�?�的结�?�：Lua 侧做不到**。实测三条路全部失败：①`UGCCampSystem.SetCampForActor(�?, 2)` �? `GetCampIDByActor` 仍返�? -1（阵营没设上）；②把 48 �?壳片�? Visibility 通道（编�? 6）改�? Ignore 后，拳击仍打�? `SkillAction_TakeDamage PickTargets Failed!`；③`AddCamp` 能建阵营（CampID=2）但无济于事。技�? `Skill_Punch_Fist_bp_C` 的目标挑选器（`UPESkillTargetPickerBase` + `UPESkillFilter_*`，含 ActorClass/Camp/EntityType 等过滤器）在引擎�?能资产里写�?�，项目内改不了；�?�把蛋变成�?�原生可打�?�，�?能改引擎�?�?/挑�?�器资产，或�? BP_WallShell 换成 UGC 官方�?受伤类并在实体类型配�?里登记（�?新建/改资产，且不保证�? picker 的类白名单）�?
  - 备注：拳击能打到的前提是玩�?��?�壳�? �? `ATTACK_REACH`(260cm)；远了拳头本来就够不到，不会掉块（属预期）�??

- **8a8cff6e#1**��2026-12-04������ BP_TextDamagableGift ����ɵ�������ʱ���ǣ�+ �����׼�ǰ��䡣
  - �ļ������ţ�`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` ���� ���� `CreateShells`��`ReceiveBeginPlay` �������ڽ� 48 �� StaticMeshComponent������ `/Test/Asset/Mesh/Egg/Egg_rXX_cYY`���Ҹ������BlockAllDynamic����`SetupHitBox`��HittBox �ŵ� 500?/+500����`PeelByCrosshair`����� `Controller:GetControlRotation()` �����󽻣���`LocateChunk`/`ApplyHit`/`RefreshPeeled`/`DropChunk`/`TryPeelByMelee`���Դ������ `StaticMesh` ���ز�����ײ������ǣ�LAYERS=1��������ڿ�δ����
  - API����Ϊ���ñ༭�� Python ����SCS ��������������� `ParentComponentOrVariableName` �ᴥ�� SSCSEditor ���Բ������༭�����Ѹ������Σ���Ϊδ���� save_package���ʲ�δ���̣����� BP û�� `PeeledBits` ������`GetReplicatedProperties` δ�Ǽ���������Ŀǰ��˫�˸��Ա���Ԥ�⡢û������ͬ����
  - ���죺PIE ʵ�⡪���ͻ����ܷ��� `CreateAndRegisterComponent`/`NewObject` ������Ƭ���ɼ���ȭ����Character ��֧�ɱ�ѡ�У��Ƿ��ӡ `GIFT_PEEL idx=`��������Ƿ����أ�HittBox �Ŵ���Ƿ��ˡ���ҪȨ��ͬ������ BP �� `PeeledBits`(string) �������� `GetReplicatedProperties` �Ǽǡ�
  - ��ע������Ŀ�� `BP_WallShell` �������� `BP_DamageableActor`��RegionActor ��֧��ȭ������У���`BP_TextDamagableGift` �� `BP_UGC_DamagableActor`��Character ��֧��ȭ����ѡ�в���Ѫ��ʵ�� 100��46����

- **8a8cff6e#2**��2026-12-04��������2 ��ť��Ϊ�����������µ� + ɾ��������Ĭ�ϵ���
  - �ļ������ţ�`Script/UI/WBP_Test1_2.lua` ���� `SpawnEgg` ��Ϊ���λ�ú�� `pc:RPC_SpawnEgg(tx, ty, z)`��ˮƽ `1200 + 550*EggCount`����ֱ�� `UGCSceneQueryUtility.QueryByLineSingle` ������Ϸ������ȡ `groundZ + 500`���򲻵����� `���Z + 410`����`Script/Blueprint/UGCPlayerController.lua` ���� ���� `GetAvailableServerRPCs` ���� `"RPC_SpawnEgg"`������ `RPC_SpawnEgg(x, y, z)`������������`SpawnActor` ���� `BP_TextDamagableGift_C`����
  - ������ɾ�� `BP_WallShell_Demo`��`BP_WallShell_C52~C56`��ֻ�ı༭���ڴ棬δ����ؿ���ɾ�󳡾��� `BP_WallShell` ����Ϊ 0����
  - ���죺PIE ʵ�⡪���㡰����2���Ƿ��ڷ��������ɵ����ͻ��˿ɼ���ȭ���ܷ���в� `GIFT_PEEL`��**��������� RPC �������� PIE ����Ч**��RPC �����������ʱ�̻������Ƿ񱣴�ؿ����û�ȷ�ϡ�

- **8a8cff6e#3**��2026-12-04������Ƭ��Ϊд���ʲ���B ��������ȥ������ʱ���ǡ�
  - �ʲ���`Asset/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.uasset` ���� ���� 48 �� `Shell_rXX_cYY` StaticMeshComponent�������������Ǽ̳����Ľ��ң����� `/Test/Asset/Mesh/Egg/Egg_rXX_cYY`�����ѱ��루Status=3���� `save_package` ���̣�`AllNodes=50`��`RootNodes=49`��
  - �ļ������ţ�`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` ���� `CreateShells` ��Ϊ `CollectShells`���������ռ����п�Ƭ��`BlockAllDynamic`���ص�������`ReceiveBeginPlay` ���õ�ͬ����ɾ�� `SHELL_MESH` ������
  - API����Ϊ��`UGCActorComponentUtility.CreateAndRegisterComponent` ֻ�ڷ��������ã��ͻ��˱� `UGCApiEnvCheck` �ܾ�������**�������������**��`UActorComponent:RegisterComponent` �� Lua �಻���ڣ����ñ� property not exist������ SCS �½ڵ��� `ParentComponentOrVariableName` �ᴥ�� SSCSEditor ���Ե��±༭���������Ѹ������Σ���ֻ�� `add_component_to_blueprint` + ��ģ�����񡢲��������ֶ��ǰ�ȫ�ģ����η� 6 ���� 48 ����ȫ���ɹ�δ������
  - ���죺���� PIE ʵ�⡪���㡰����2���Ƿ��ڷ��������ɵ����ͻ����ܷ񿴵���Ƭ��ȭ���Ƿ��ӡ `GIFT_PEEL idx=`��

- **8534e3f2#1**（2026-12-04）：蛋壳剥落改为「准星射线命中哪片就剥哪片」。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— 新增 `GetAimRay` / `FindShellByRay`（`UGCSceneQueryUtility.QueryByLineSingle` + 命中组件与已收集 48 片用 `==` 认片），`PeelByCrosshair` 改为射线优先、球面近似只作兜底；`LocateChunk` 列号改为 `COLS - 1 - floor(u/2π*COLS)`（镜像修正，兜底路径用）。
  - API·行为（客户端 PIE 实测）：`QueryByLineSingle` 的 `WorldContextObject` 传玩家 pawn 有效，传蛋 actor 会 `bHit=false`；射线结果的 `hit.Component` 用 `UGCObjectUtility.GetObjectName` 解不出名字（返回 `IntProperty_xxx`），只能与已收集组件做 `==` 比对；`HittBox`（半边长 500 立方盒、OverlapAllDynamic）不挡 Teleport 射线。壳片列号是顺时针编号（c00≈337.5°、c07≈22.5°），即原「方位角/45°」假设的镜像——原 bug 根因：同一准星射线真实命中 `Shell_r04_c02`，旧代码算成 `Shell_r04_c05`。
  - 备注：改后未做端到端验证——热重载后模块级 `State` 被重置（壳片表空），新函数读空表返回 nil；需重开 PIE 由 `BeginPlay` 重新 `CollectShells` 后验证（打一拳看 `GIFT_PEEL idx=`）。DS 侧射线未验证，失败会落到球面近似兜底。

- **1b37787e#1**（2026-12-04）：BP_TextDamagableGift 改 3 层 12×8（288 片），壳片无碰撞、靠胶囊命中点算格子。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— 重写：`COLS=12/ROWS=8/LAYERS=3`，组件名 `Shell_l%02d_r%02d_c%02d`；`LocateChunk` 改「命中点高度定纬度 `v=acos(dz/EGG_H)` + 方位定经度」（列号镜像不变）；`GetPeelLayer` 按层找最外层未剥；`CollectShells` 不再开碰撞；`SetupHitBody` 把 `CollisionCylinder` 设 `350/500` 并 `BlockAllDynamic` 当唯一命中体；`FindHitOnSelf` 用 Blocker 组件比对。
  - 资产：`Asset/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.uasset` —— 删旧 48 个 `Shell_rXX_cYY`，新增 288 个 `Shell_l{0..2}_r{0..7}_c{0..11}`（网格 `/Test/Asset/Mesh/Egg12`，层缩放 1 / 0.915 / 0.835，NoCollision、Movable、关导航，内两层 `OverrideMaterials` = `MI_EggLayer2/3`），已编译保存；新增 `/Test/Asset/Mesh/Egg12`（96 网格 + `T_EggL1/T_EggL2` 灰贴图 + `MI_EggLayer2/3`）；删除旧 `Asset/Mesh/Egg`（48 网格 + 48 MI）、`BP_WallShell`、`Script/Blueprint/BP_WallShell.lua` 及 `UGCLuaBindFiles.txt` 中对应行。
  - API·行为（实测）：`ue.import_asset` 每导入一个文件弹一次「FBX导入选项」对话框（MCP 调用会挂起并报 `PARKED_CALL_IN_PROGRESS`）；**导入与已存在资产同名的网格会触发 `Assertion failed: RenderData [StaticMeshBuild.cpp:258]` 并把编辑器直接崩掉**（复现两次），必须跳过已存在资产、覆盖确认框选「否」；`ue.delete_asset` 可用但慢（每个数秒，96 个删了两轮）；`StaticMesh` / `OverrideMaterials` 这类复杂属性只能走 `ToolsetProxy('ObjectToolset').SetProperties`。
  - 待办：PIE 未实测（用户自己看）——开 PIE 打不同高度/方位，核对 `GIFT_PEEL idx/layer` 与掉片是否对得上；确认胶囊 `BlockAllDynamic` 是否挡人、是否影响父类 `BP_UGC_DamagableActor` 受击；`WBP_Test1` 的「测试1」按钮现在 `LoadClass(BP_WallShell)` 空跑。

- **4f41e680#1**（2026-12-04）：蛋改成不吃伤害（不掉血、不死）。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `ReceiveBeginPlay` 新增 `self.bCanBeDamaged = false`（伤害在引擎入口返回 0）；一度加的 `PreOverrideDamageValue` 已撤回删除。
  - API·结论（L1）：本 BP 的 native 父类是 `AUGCGenericCharacter`（资产内含 `Class'/Script/UGCGame.UGCGenericCharacter'`；LuaHelper 记 `GenericDamagableActor_C:AUGCGenericCharacter`），**不是** `AUGCMobCharacter`（两者是兄弟类）。因此只在 `AUGCMobCharacter` 上声明的 `PreOverrideDamageValue` / `PreTakeDamageEvent` / `PostTakeDamageEvent` / `BPDie` 在本类不会派发——文件里现存的 `PostTakeDamageEvent`（血量抖动+剥壳）与 `BPDie`（死亡掉落）很可能从未被调用。`bCanBeDamaged` 是 AActor 的 ReadWrite 属性（引擎注释：为 false 时不再调伤害事件）。
  - 待办：PIE 实测拳击/射击蛋是否掉血、是否死亡；若仍掉血，备用方案 `UGCAttributeSystem.SetGameAttributeValue(self, UGCNativeGameAttributeType.Character_bInvincible, 1)`（同样仅 L1）。
  - 备注：另一会话在 15:15~16:18 间已把本文件改写成 12×8×3 三层壳（`COLS=12`/`ROWS=8`/`LAYERS=3`、`ChunkKeyFromComponent`、`ApplyHit(HitLocation, HitNormal)`），本次改动落在该版本上。
- **4f41e680#2**（2026-12-04）：掉壳改到「伤害前置」里，删掉每帧检测。
  - 更正：上一轮 #1 说「PostTakeDamageEvent / BPDie 不会被派发」是错的（用户确认它们存在且会被调用），以 #2 为准。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua`：撤回 `ReceiveBeginPlay` 里的 `self.bCanBeDamaged = false`（不撤则伤害事件不进前置钩子）；新增模块级 `BP_TextDamagableGift.GetAttackerPawn(EventInstigator, DamageCauser)`；新增 `PreOverrideDamageValue(Damage, DamageType, EventInstigator, DamageCauser, Hit)` —— 先 `PeelByCrosshair(GetAttackerPawn(...))` 剥壳再 `return 0`；删除 `TryPeelByMelee` 及 `ReceiveTick` 里的调用。`PostTakeDamageEvent` / `BPDie` 未动。
  - 待办：PIE 实测——拳击/射击是否掉壳（`GIFT_PEEL` 打印）、蛋是否不掉血不死；`PreOverrideDamageValue` 返回 0 能否真正清零最终伤害（仅 L1 静态）。
  - 备注：`ChunkKeyFromComponent` 当前无调用（上一层三层壳改造后 `ApplyHit` 只收命中点，不再收组件）；`GetReplicatedProperties` 仍登记 `ShakeSpeed`/`ShakeAmplitude`，伤害清零后实际不再变化。
- **5d7792d4#1**（2026-12-04）：蛋壳换成 406 片不规则 Voronoi 碎片（3 层共 1218 组件），内两层默认隐藏、材质统一。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— 删 `COLS/ROWS`，改 `SHARDS=406`；`ChunkName(layer, idx)` → `Shell_l%02d_s%03d`；`LocateChunk` 改为「命中点→按 EGG_R/EGG_H 归一化→406 个种子取最近」；`CollectShells` 里内两层 `SetVisibility(false)`；`HideChunkLocal` 剥落时把下一层显出来；`DropChunk` 加了未使用的 `Spin` 字段。
  - 资产：`Asset/Mesh/EggV2/EggShards_Shard_s000..s405`（406 个 StaticMesh，由离线生成的 EggShards.fbx 一次导入）；`BP_TextDamagableGift.uasset` 删旧 288 个 `Shell_lXX_rYY_cZZ`、加 1218 个 `Shell_lXX_sYYY`（缩放 1.0 / 0.915 / 0.835，材质 MI_defaultMat / MI_EggLayer2 / MI_EggLayer3）。原资产备份 `BP_TextDamagableGift.uasset.bak-v1`。
  - API·行为（实测）：`add_component_to_blueprint(bp, StaticMeshComponent, name)` 返回组件模板，路径是 `..._C:名字_GEN_VARIABLE`，配合 `ToolsetProxy('ObjectToolset').SetProperties(InstancePath=..., ValuesJson=...)` 可设 `StaticMesh`/`RelativeScale3D`/`OverrideMaterials`，1218 个共约 9 秒；`remove_component_from_blueprint(bp, 组件名)` 对**已编译**的组件有效，对同会话刚加、尚未 compile 的组件无效（静默不删）。
  - 工具链：本机无 UnrealPak/Blender，FBX 用 ASCII FBX 7.4 自写；UE 导入轴向实测 FBX(x,y,z) → UE(x,z,y)，即写文件时要写 (x,z,y)。FBX 导入会弹「FBX导入选项」，点右下「导入」按钮（窗口 900x814 时约在 +788,+798）。
  - 场景机制：`/Game/美术资源/材质/默认/` 那批官方母材质**运行时不存在**（`LoadObject` 返回 nil），UGC 游戏里只能用 `/Test` 与 `MR_UGC_*` 中继材质；中继材质只有 `Op_None`（Opaque，无遮罩），所以「材质打洞」的假剥落方案在平台上做不了。
  - 待办：PIE 实测（需重启 PIE，RPC 白名单与 BP 组件改动都要重开）——406 片是否无缝拼成蛋、出拳是否 `GIFT_PEEL idx=<1..406> layer=1`、剥开后中层是否出现、内两层是否真的默认不可见。

- **5d7792d4#2**（2026-12-04）：补内核球 + 收紧层间距，修「洞口漏天空」。
  - 资产：新增 `Asset/Mesh/EggV2/EggCore`（32x16 椭球，解析法线，由自写 FBX 导入）；`BP_TextDamagableGift` 新增组件 `Shell_core`（EggCore ×0.55，材质 MI_EggLayer3，不投影），内两层 RelativeScale3D 由 0.915/0.835 改为 **0.96/0.92**（812 个组件批量改）。
  - 原因：蛋是空心单面壳，洞口正对内层碎片时，洞缘与内层之间的环缝会直接看到腔内另一侧（背面剔除）→ 天空透进来；近距离（1~2m）视差会把这个环缝放大到洞面积的 1/3 左右。内核球封住视线即可，同时给洞内一个暗底。
  - 现象记录（实测探针）：`DBG1` 外壳 406 片中 4 片被剥、中层 4 片被显露、三层其余全隐藏 → 隐藏/显露逻辑本身是对的；`DBG2` 4 片已 detach 且 pivot 掉到 z≈-4520（初速 260 + g=980，3.5s 后约 -51m），所以「看不到掉落」是掉得太快太远、不是没掉。
  - 待办：PIE 重启后再看——洞口是否不再漏天、掉落是否需要减速（当前 1.1s 内就落到地面以下）。

- **5d7792d4#3**（2026-12-04）：修「蛋里外反了」——碎片 FBX 绕序需先逆序，导入后才正面朝外。
  - 现象：外壳/内核/内层都渲染成「内表面」，看起来像洞口直接露底；内核球（0.55 缩放）会画在外壳前面（因为外壳近侧面被剔除，我们看到的是远端内壁），移动内核会让它跟着动。
  - 判据：把 406 片外层组件的 RelativeScale3D.X 改成 -1（镜像翻身 = 翻转绕序），内核立刻被正确挡住 → 确认绕序问题。
  - 修复：`_tmp_egg/fbx_write.py` 写面时改成 `f a c b`（逆序）；重新生成 EggShards.fbx / EggCore.fbx，导入到 `Asset/Mesh/EggV3`（406 片 + EggCore），并把 1218 个组件 + `Shell_core` 的 StaticMesh 全部重指到 EggV3（10.6 秒）。
  - 教训（对以后所有自写 FBX）：UE 的 FBX 导入会再翻一次绕序，所以文件里要反着写；只检查「几何法线 vs 顶点法线同向」不够，必须看运行时实际哪一面被剔除。
  - 备注：这轮为排查临时把 MI 设过 TwoSided，已全部还原为 BLEND_Opaque / TwoSided=false。

- **5d7792d4#4**（2026-12-04）：碎片放大 2% 消掉接缝处的漏光缝（EggV4）。
  - 现象：外壳拼好后到处是发丝状的细缝，透出天空/背景；原因是相邻 Voronoi 碎片在角点处并非严格共点（浮点与裁剪顺序导致），加上蛋是空心单面壳，缝隙后面没有东西。
  - 修复：`gen_shards.py` 里每个碎片以自身质心为心放大 2%（面积 199→207m²，相邻片重叠约 0.7~1.4cm），再给每片 0~0.9‰ 的随机径向外偏避免共面 z-fighting；重新导入 `Asset/Mesh/EggV4`，1218 个组件重指（6.9 秒）。
  - 备注：内核球缩放到 0.90（贴到最内层 0.92 后面），用来兜住洞口视线；掉落初速 120、重力 600、存活 2.5s。

- **5d7792d4#5**（2026-12-04）：碎片改用「整球三角面聚类」生成（EggV5），从几何上消灭接缝。
  - 做法：`gen_shards_tri.py` —— icosphere 细分 6 级（81,920 三角形），每个三角形按重心就近归到 406 个种子之一，再做 3 轮随机边界扰动（6% 三角形改跟邻居）；按标签分组输出 406 个网格。
  - 关键性质：所有碎片来自同一张三角网，相邻碎片**共用完全相同的顶点坐标** → 天然闭合，不需要放大/重叠，也不会 z-fighting；边界是沿三角边的锯齿（约 7.5cm），看起来像碎石断面。
  - 资产：`Asset/Mesh/EggV5`（406 片，每片 41~108+ 三角），1218 个组件重指（6.9 秒）+ 编译保存。
  - Lua：`SEEDS` 换成 `egg_shards_tri/seeds.json` 的 406 个种子（顺序 = 网格 s000..s405），否则「打哪片」会错位；已跑语法检查。
  - 代价：外壳三角面 6.7k → 82k（三层共用网格，默认只显示外层）。

- **5d7792d4#6**（2026-12-04）：修 FBX 写面 bug（碎片散成三角网的真因），改用「整球三角面聚类 + 边界吸附」的分片（EggV8）。
  - 根因：`fbx_write.py` 早先为了翻转绕序，把三角形写成 `a, ~c, b`。FBX 里「多边形最后一点的索引按位取反」是**结束标记**，`~c` 出现在第二位等于把多边形截成 2 个点，于是 UE 读到的是一堆退化多边形 → 每片碎成散三角（表现：静态网格编辑器里 67 个三角满天飞、蓝图视口里全是洞）。正确写法是 `a, c, ~b`。
  - 修复后校验：EggV8/Shard_s000 = 209 三角 / 127 顶点 / 包围盒 76x84x8 / **1 个连通块**（与生成端一致）。
  - 分片算法：icosphere 细分 6 级（81,920 三角）→ 三角面按种子就近归属 → 3 轮 Lloyd 松弛（每片 155~240 面）→ 一次小抖动打散形状 → 边界顶点吸附到两种子中垂面（裂缝变直线）。
  - 资产：`Asset/Mesh/EggV8`（406 片），1218 组件重指（3.7 秒）+ 编译保存；Lua `SEEDS` 与本版网格同源，语法检查通过。
  - 备注：EggV3~V7 都是这个 bug 的产物，可整体删除；V2 是绕序未翻之前的版本（拓扑对、里外反）。

- **cf2b517e#1**（2026-12-07）：把 BP_TextDamagableGift 的蛋从 3 层（1218 片）改成 1 层（406 片），其余不变。
  - 资产：`Asset/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.uasset` —— 删 `Shell_l01_*` / `Shell_l02_*` 共 812 个 StaticMeshComponent，保留 `Shell_l00_*`×406 + `Shell_core` + `StaticMesh` / `HittBox` / `DynamicBoxObstacles` / `ActorMark` / `UGCPresetCommonDropItemComponent`；编译保存，1,324,559 → 860,806 字节，改前备份 `BP_TextDamagableGift.uasset.bak-v2`；壳片网格仍是 `/Test/Asset/Mesh/EggV9`（406 片 + `MI_defaultMat`，未改）。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `LAYERS` 3→1（`CHUNK_NUM` / `Bits` / `SetBit` / `GetPeelLayer` / `RefreshPeeled` 随之按 406 工作；`HideChunkLocal` 里「剥掉后露出下一层」在单层下自动空转）；删 812 行失效 `---@field Shell_l01_*/Shell_l02_*` 注解（2062 → 1250 行）；`SHARDS` / `SEEDS` / `EGG_R` / `EGG_H` / 命中与剥落逻辑 / 抖动 / `BPDie` 均未动。
  - 待办：PIE 待用户自己验收 —— 出拳应打印 `GIFT_PEEL idx=<1..406> layer=1`，洞口看到的是 `Shell_core` 内芯球而不是下一层壳，碎片掉落正常；组件改动必须重启 PIE 才生效。

- **8e2bd6e3#1**（2026-12-07）：蛋壳裙边颜色/法线修复（EggV10），并修生成端 FBX 头格式。
  - 文件·符号：`<AI>/.agents/skills/ugc-egg-shell/scripts/gen_egg_shards.py` —— `write_fbx` 新增 `tri_normals`（裙边三角用自身面法线，外表面仍用径向）、法线按多边形顶点序 `a,c,~b` 写出、`CreationTimeStamp` 改回多行块；`preview_egg.py` 改为读真实网格渲染四图（整蛋/单片正背面/破洞），不再只画 Voronoi 图案。
  - 资产：`Asset/Mesh/EggV10`（406 片 + `MI_defaultMat`）；`BP_TextDamagableGift.uasset` 的 406 个 `Shell_l00_s*` 组件 StaticMesh 重指 EggV10 并编译保存（三角数仍 118,752，几何未变，只有法线变了）。
  - API·行为（实测）：本引擎 FBX 导入器不认单行的 `CreationTimeStamp: { Version: 1000, ... }` —— 报「未能创建资产 '/…/EggShards'」且**不弹**「FBX导入选项」；改回多行块后立刻正常。证据：同参数的另一份 FBX（多行头）可导入，单行头的不行。
  - API·行为（实测）：`call_toolset` 的 `params` 必须传 JSON **字符串**（传对象会报 missing required parameter 'Files'）；`ImportAsset` 需要目标目录先在资产库存在（`CreateFolder`）。
  - 待办：PIE 待用户验收 —— 打掉一片后洞口断面应有明暗分界（旧版 EggV9 是一块黑板）。组件改动必须重启 PIE 才生效。
- **6b577579#1**（2026-12-07）：蛋壳材质开双面（A 方案），修「碎片从背面看整片消失」。
  - 资产：`Asset/Mesh/EggV10/MI_defaultMat.uasset` —— `BasePropertyOverrides` 设 `bOverride_TwoSided=True` / `TwoSided=True`，其余（`BLEND_Opaque` / `MSM_DefaultLit` / `OpacityMaskClipValue 0.333333`）不变；26,071 → 26,529 字节，改前备份 `MI_defaultMat.uasset.bak-single`。406 个 `Shell_l00_s*` 组件共用这一个 MI，故一次全生效；`Shell_core` 仍用 `Egg12/MI_EggLayer3`（未改，它露出的是球的外表面）。
  - 原因：技能产出的碎片是「单面开背」壳（406/406 未闭合，每片只有外表面 + 7cm 裙边，无内表面），MI 又是单面 Opaque（`TwoSided=False`）→ 背面剔除，从背面看正面整片消失、只剩裙边一圈。
  - API·实测（L2，写入 + 读回 + 落盘）：`ToolsetProxy('ObjectToolset').SetProperties(InstancePath=MI, ValuesJson={"BasePropertyOverrides": base})` 生效，读回 `TwoSided=True` / `bOverride_TwoSided=True` / `BlendMode=BLEND_Opaque`；`ue.load_object(MaterialInstanceConstant, path).save_package()` 可保存 MI，但会打 `no file mapped to UPackage ... setting its FileName` 警告，文件确实落盘（字节数变化可验）。
  - 待办：PIE 验两处 —— 打掉一片后钻进洞口看远侧内壁是否还透天空、掉落碎片翻面是否还消失。若该构建不吃 `BasePropertyOverrides.TwoSided`，退回 B（生成端补内表面焊成闭合壳，约 200k 三角）。

- **6b577579#2**（2026-12-07）：查明「MI 上覆盖 TwoSided 无效」的真因——中继材质按**资产身份**决定单双面，不吃 BasePropertyOverrides。
  - API·实测（L2，客户端探针）：运行时 `Shell_l00_s000` 的材质是 `MI_defaultMat`，读 `m.BasePropertyOverrides.TwoSided=true`（覆盖确实进了运行时），画面照样透 —— 说明渲染端忽略了 MI 的 BPO 覆盖。
  - API·实测（L2）：把 406 个壳片 `SetMaterial` 换成 `/Game/UGC/Materials/MaterialIRelay/M_UGC_PBR_Base/MR_UGC_PBR_1T_Op_None_2S`（官方自带 `TwoSided=True` 的中继变体）后，洞里不再透天空；换回 `MI_defaultMat` 立刻复现。故：双面必须靠**换中继材质**，不能靠改 MI 覆盖。
  - 副作用：直接把组件指到 `_2S` 会让蛋变成纯白 —— `_2S` 不带 `MI_defaultMat` 那三个参数（`Albedo=T_Base_White_sRGB` / `SwitchNormalNRX_A=0` / `SwitchBaseColorA=(0,0,0,0)`）。正式做法是把 `MI_defaultMat` 的父级改成 `_2S`，参数随 MI 保留。
  - 遗留：`Shell_core` 用的 `Egg12/MI_EggLayer3` 仍带 12/4 排查时留下的 `bOverride_TwoSided=True`（球是闭合的，不影响画面，可清）。
  - 探针工具链：新协议客户端的 `doluastring` 需要 `player_keys: [<int>]`（`probe.py` 尚未支持，改走 `_tmp_egg/inject_client.py`）；player_key 可由 DS 侧 `UGCGameSystem.GetAllPlayerKey()` 取到（本次=10001）。

- **6b577579#3**（2026-12-07）：蛋壳改双面（正式落地，A 方案）—— `MI_defaultMat` 父级换成官方 `_2S` 中继材质。
  - 资产：`Asset/Mesh/EggV10/MI_defaultMat.uasset` —— `Parent` 由 `MR_UGC_PBR_1T_Op_None` 改为 `MR_UGC_PBR_1T_Op_None_2S`（同目录、官方自带 `TwoSided=True`）；三个参数 `Albedo=T_Base_White_sRGB` / `SwitchNormalNRX_A=0` / `SwitchBaseColorA=(0,0,0,0)` 全部保留（换父级不掉参数）；406 个 `Shell_l00_s*` 组件引用未动。备份 `MI_defaultMat.uasset.bak-single`（父级改动前的原件另见 `#1`）。
  - 资产：`Asset/Mesh/Egg12/MI_EggLayer3.uasset` —— 清掉 12/4 排查遗留的 `bOverride_TwoSided/TwoSided=True`，恢复 False（内核球是闭合的，本不需要双面）。
  - 验证（L2，PIE 重启后同机位 A/B）：单面时洞口透出天空与云，换 `_2S` 后同一洞口只见灰色内壁、无天空；蛋面本身外观无变化（此前的“变白”是换材质时丢了 Albedo 等参数所致，换父级不会）。
  - 结论：中继材质按**资产身份**决定单双面，MI 的 `BasePropertyOverrides.TwoSided` 在渲染端被忽略（`#2`）—— 以后要双面一律换到 `_2S` 变体。
  - 备注：验证时用 `UGCActorComponentUtility.SpawnActor` 在玩家旁生成临时蛋、`ApplyHit` 打洞、拍照后 `K2_DestroyActor` 销毁；期间 PIE 已按要求重启过一次（`submode_id=0`，单人）。

- **f7f8e625#1**（2026-12-07）：碎片脱落 0.2s 后开 BlockAll 碰撞并交给物理（路线1：改网格资产 + 改 Lua）。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— 新增常量 `DEBRIS_COLLIDE_DELAY = 0.2` 与 `BP_TextDamagableGift:StartChunkPhysics(item)`；`DropChunk` 的 Falling 记录加 `Age` / `bPhysicsOn`；`ReceiveTick` 里 `Age >= 0.2` 时调 `StartChunkPhysics`（`SetCollisionProfileName('BlockAll')` + `SetCollisionEnabled(3)` + `UGCPhysicsUtility.SetSimulatePhysics` / `SetLinearVelocity` / `SetAngularVelocity`），此后该片不再走手工积分与传送。
  - 资产：`Asset/Mesh/EggV10/EggShards_Shard_s000..s405.uasset`（406 个）—— `BodySetup.CollisionTraceFlag` 由 `CTF_UseComplexAsSimple` 改为 `CTF_UseSimpleAndComplex`，并写入 `AggGeom.BoxElems` 单盒（每片 AABB：Center=包围盒中心，X/Y/Z=边长，取自离线 regenerated `egg_shards_tri/bounds.json`；seeds.json 与 Lua SEEDS 逐位一致，可认为同源）；逐个 `save_package`，406/406 成功、19.7s。
  - API·行为（实测）：`UGCPhysicsUtility.SetSimulatePhysics` 对 ComplexAsSimple 网格被引擎拒绝（`PIE: Warning: Trying to simulate physics on ... but it has ComplexAsSimple collision`，`IsSimulatingPhysics` 恒 false，碎片一动不动）；`K2_SetWorldLocation(..., bSweep=true, ...)` 对非 root 的子组件不产生阻挡（每帧精确到位，一路穿到 z=-600）；`ObjectToolset.SetProperties` 能写 `BodySetup.AggGeom.BoxElems` 与 `CollisionTraceFlag`，`GetAllProperties` 的 `InstancedValues` 可读回校验。
  - 待办：PIE 实测（网格改动不热更，必须重启）—— 出拳剥一片，看 `GIFT_PEEL`、0.2s 后碎片是否受重力下落、是否停在地板高度且不穿地、BlockAll 是否挡人；盒体 X/Y/Z 按"全长"写入这一假设未实测（若落地悬空或沉入，改半长或加误差补偿）。
  - 备注：Lua 侧 `GetLocalBounds()` 调用会把客户端直接打崩（已复现一次，PIE 退出），不要再调；包围盒改在离线 generator 里算。当前 PIE 已停止（被上述崩溃带停），未重启。

- **2c0cf7bc#1**（2026-12-07）：蛋不吃伤害——受击时先剥壳，再把这次伤害清零。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— 新增 `BP_TextDamagableGift.GetAttackerPawn(EventInstigator, DamageCauser)` 与 `BP_TextDamagableGift:PreOverrideDamageValue(Damage, DamageType, EventInstigator, DamageCauser, Hit)`（服务器端剥一片后 `return 0`）；`PostTakeDamageEvent` 里内联取 pawn 的重复代码改为调 `GetAttackerPawn`，并保留为兜底剥壳 + 血量抖动。
  - 待办：PIE（须重启）实测——打蛋应打印 `GIFT_PEEL`，同时血量不变、不飘伤害数字、打不死（`BPDie` 的掉落不再触发）；若 `PreOverrideDamageValue` 在本类（`GenericDamagableActor` 分支）未被派发，伤害会照旧扣，此时退回 `PostTakeDamageEvent` 里用 `UGCAttributeSystem.SetGameAttributeValue` 把血量抬回。
  - 备注：`PreOverrideDamageValue` 在 LuaHelper 里只声明于 `AUGCMobCharacter`（生效范围服务器），本类是否为派发目标仅 L1 确认；伤害清零后 `ShakeSpeed`/`ShakeAmplitude` 不会再被写入，`ReceiveTick` 里的抖动块自然失效（礼物盒已隐藏，本无可见效果）。

- **46ee8c1c#1**（2026-12-07）：蛋壳改成三层（删内核、层间距 7.5cm、第三层无裙边），三层材质全改双面。
  - 资产：`Asset/Mesh/EggV11`（第二层，源 _tmp_egg/L2，r342.5/h492.5，有 7cm 裙边）、`Asset/Mesh/EggV12`（第三层，源 _tmp_egg/L3，r335/h485，`--thick 0` 无裙边）；两层各 406 片都补了简单碰撞盒（`BodySetup`：`CTF_UseSimpleAndComplex` + AABB `BoxElems`）。`Asset/Mesh/Egg12/MI_EggLayer2`、`MI_EggLayer3` 的 Parent 换成 `MR_UGC_PBR_1T_Op_None_2S`（贴图 T_EggL1/T_EggL2 保留）。`BP_TextDamagableGift.uasset` 新增 812 个组件 `Shell_l01/l02_s000~405`（网格 EggV11/EggV12、缩放 1.0、材质 MI_EggLayer2/3），删掉 `Shell_core`，共 1220 组件，已编译落盘。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `LAYERS` 1→3（命中/剥层/露层逻辑本身按 LAYERS 工作，未改）。
  - API·行为（L2 实测）：`editor_save_all()` 能把 ImportAsset 后只在内存里的 406 个网格落盘；`add_component_to_blueprint` + `ToolsetProxy.SetProperties` 加 812 组件约 1.5s（同期那次 120s 超时是资产注册表全量扫描、内存涨到 20GB 造成的，不是组件接口慢）；`ue.load_object(MaterialInstanceConstant, path)` 拿到的 UObject 用 `get_property('Parent')` 读父级（没有 `get_editor_property`）；`save_package` 前的 no-file-mapped 警告不影响落盘。
  - PIE 实测（重启后）：蛋 1219 个 StaticMesh 组件 / 1218 片；三层各 406 且无 `Shell_core`；三层材质父级都是 `_2S`；同一命中点连打三次 `GIFT_PEEL idx=206 layer=1/2/3`；脱落碎片 0.2s 后 `sim=true en=3`，layer2/layer3 碎片同样受重力。
  - 备注：`EggV11/MI_defaultMat`、`EggV12/MI_defaultMat` 是导入自动生成、当前无人引用（组件用的是 Egg12 的两个 MI）。

- **3881b082#1**（2026-12-07）：蛋壳命中改成「准星射线直接打壳片」，并修 LocateChunk 的朝向错位。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `CollectShells` 壳片改开查询碰撞（`bCanEverAffectNavigation=false` + `SetCollisionProfileName('BlockAllDynamic')` + `SetCollisionEnabled(1)`，原为 `SetCollisionEnabled(0)`）；`SetupHitBody` 让胶囊/Box 对 `SHELL_TRACE_CHANNEL=3`(Visibility) 响应改 Ignore（胶囊其余通道与阻挡不变）；新增 `TraceChunk(pawn, eye, dir)`（`QueryByLineSingle` + Teleport，命中组件与 `s.Comps` 逐个 `==` 比对，返回片号与命中点）；`PeelByCrosshair` 改为 TraceChunk 优先、打不到才退回「朝玩家那面」；`LocateChunk` 命中点先按蛋 yaw 求逆到局部空间再比种子；`ApplyHit(idx, HitNormal)` 改收片号；删除 `FindHitOnSelf` 与 State 的 `Blockers`。
  - API·行为（L2，客户端探针）：`ESceneQueryType.Teleport`=0 走 **Visibility(3)**；壳片开 BlockAllDynamic 后该射线直接命中 `Shell_l00_sNNN`；蛋胶囊在 Visibility 上拦 15/48 方向、HittBox 不拦 Teleport（只拦 PlayerHand/Bullet）；`hit.Component` 与已收集组件 `==` 可比，但 `UGCObjectUtility.GetObjectName(hit.Component)` 解不出名字；`UE.GetFullName(hit.Actor)` 传 LuaWeakObjectPtr 会把客户端打挂（14:19 复现一次）。
  - 精度（实测 36 条射线，28 条命中壳片）：命中片与该方向最近种子只有 1 条不一致（边界处差一片，夹角 6.7°），中位偏差 3.9°。
  - 待办：重启 PIE 后实打验收——不同方位/高度出拳，`GIFT_PEEL idx` 应与掉片位置对得上；确认 406 片开查询碰撞后无 nav 警告、不卡顿；确认子弹/伤害链仍先落 HittBox。

- **dc68f90d#1**（2026-12-07）：修「蛋壳碎片脱落后不往下掉」——物理交接改成「置模拟标志后强制重建刚体」。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` — `StartChunkPhysics` 在 `UGCPhysicsUtility.SetSimulatePhysics(true)` 之后补 `SetCollisionEnabled(0)` → `SetCollisionEnabled(3)` 逼引擎按新标志重建刚体；`SetLinearVelocity` / `SetAngularVelocity` 移到重建之后（重建会清速度）。
  - 原因（L2 实测）：壳片在 BeginPlay 时已带运动学刚体；只把 `bSimulatePhysics` 置真**不会重建已有刚体**，于是标志为真、体仍是运动学 → 只跟随组件传送、不受重力/速度驱动。表现＝碎片被脚本传送 0.2s（下移 21cm）后冻在原地。
  - API·行为（实测，客户端与 DS 一致）：运动学体上 `SetPhysicsLinearVelocity(-800)` 跨帧原样保留（不随重力变化）、`ApplyImpulse(-5000)` 不改速度、位置一帧不动、脱离父级且不跟蛋移动；改成「`SetCollisionEnabled(0)` → `SetSimulatePhysics(true)` → `SetCollisionEnabled(3)`」后同一片 z 1500→370.9 落地 `vz=0`；「现有顺序 + 末尾 off→on」同样 z 1500→381.6 落地。`comp.bSimulatePhysics` 属性在 Lua 读不到（nil），只能用 `IsSimulatingPhysics()`。
  - 待办：用户自行重开 PIE 验收 —— 打一片后碎片应下落并停在地板上；若碎片在蛋面附近被蛋胶囊（`BlockAllDynamic` 350/500）顶住或弹出，需再处理碎片刚体与蛋胶囊的重叠。

- **dc68f90d#2**（2026-12-07）：壳片碰撞盒由「轴对齐 AABB」改为「贴合薄片朝向的 OBB」（三层 1218 片）。
  - 资产：`Asset/Mesh/EggV10|EggV11|EggV12/EggShards_Shard_s000..405.uasset`（各 406）— `BodySetup.AggGeom.BoxElems[0]` 写入 `Center` + `Rotation`（FRotator）+ `X/Y/Z`（全尺寸），`CollisionTraceFlag` 保持 `CTF_UseSimpleAndComplex`；1218/1218 成功、73.5s，读回 Rotation 已落盘。OBB 由各层 FBX 顶点按「片自身法线」建系算出（`_tmp_egg/obb_L1|L2|L3.json`），FBX 与各层 bounds.json 逐片偏差 0.0000cm；换完体积比 OBB/AABB 中位 0.34/0.45/0.35，薄轴=盒 Z 406/406。
  - 原因（L2 实测）：壳片局部坐标为蛋坐标（顶点烘死、组件都在蛋心），薄方向是蛋面法线；用 AABB 时中纬度片被包成砖（406 片中长短比<1.5 有 87 片，s050=86.7/60.1/78.5），刚体是砖 → 落地停在"哪个面都行"的近立方体上 → 真实薄片与地面夹角 30~82°（s050=82.4°）＝"立着"；AABB 本身薄的片（s000 薄轴 7.6cm）落地夹角仅 3.8°，对照组吻合。
  - API·行为（实测）：`FKBoxElem` 的 X/Y/Z 是**全尺寸**——落地后片心离地精确等于「竖直那条轴尺寸/2」（86.7/2=43.35↔43.3、43.2/2=21.6↔20.6、23.3/2=11.65↔11.2），故写全尺寸正确、不用乘 0.5；`ToolsetProxy('ObjectToolset').SetProperties` 能写 `Rotation` 并随 `save_package` 落盘。
  - 待办：重启 PIE 验收——丢几片应平放（片平面与竖直夹角 ~0°、片心离地 ≈ 厚度一半 2~6cm）。另：碎片在蛋面附近会被蛋胶囊（`BlockAllDynamic` 350/500）顶开/贴壁下滑，属独立问题，若换盒后仍出现贴近蛋竖直停住，需再查胶囊。
- **0e003257#1**（2026-12-07）：蛋壳片默认关物理 + 蛋壳碎片对玩家碰撞忽略。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `CollectShells` 每片在 `SetCollisionEnabled(1)` 后补 `UGCPhysicsUtility.SetSimulatePhysics(comp, false)`（脱落前默认关物理）；`DropChunk` 在 `DetachFromParent` 之后补 `comp:SetCollisionResponseToChannel(2, 0)`（Pawn 通道→Ignore，从脱落那一刻起就不挡人）；`StartChunkPhysics` 在 `SetCollisionProfileName('BlockAll')` 之后补同样一次（BlockAll 会把 Pawn 通道重置成 Block，不补则落地碎片又挡人）。
  - 待办：PIE 实测——脱落前壳片 `IsSimulatingPhysics` 为 false；打掉几片后碎片照旧落地停住、玩家能穿过落地碎片（不挡人、也推不动碎片）；蛋本体的胶囊阻挡不受影响。
  - 备注：物理交接仍是原 `DEBRIS_COLLIDE_DELAY=0.2`，剥落判定/速度/寿命未动；只改 Lua，编译级语法检查通过（luaparser）。

- **954f6943#1**（2026-12-07）：蛋壳碎片到点行为由「隐藏消失」改为「关物理原地定格」（碎片不再消失）。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `ReceiveTick` 的 `item.Life <= 0` 分支：删 `SetVisibility(false, true)` 与 `SetCollisionEnabled(0)`，改 `UGCPhysicsUtility.SetSimulatePhysics(item.Comp, false)`（pcall 包裹），仍 `table.remove(list, i)` 出表；`DEBRIS_LIFE = 2.5` 保留，语义改为「下落多久后关物理」，上方补注释。
  - 备注：关物理只动模拟标志，碰撞保持 `BlockAll`（落地碎片是静态阻挡，挡子弹/射线；Pawn 通道已 Ignore 故不挡人）；`SetSimulatePhysics(comp, false)` 在同文件 `CollectShells` 已在用（BeginPlay 关物理），本次是运行中关掉已在模拟的体。
  - 待办：PIE 实测 —— 碎片约 1s 落地、2.5s 到点应原地定格（不跳回蛋心、不弹起）、常驻可见、仍挡子弹不挡人；整蛋打光后 406 片常驻绘制且物理体全部停。落点稳定性属 L1 推断；碎片被抛到空中时硬计时到点会定格在半空（需要可把 `DEBRIS_LIFE` 调到 5）。

- **954f6943#2**（2026-12-07）：碎片「到点关物理」由固定 2.5s 计时改为停稳判定（线速度低于阈值并持续 0.2s 才定格）。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— 删 `DEBRIS_LIFE`，新增 `DEBRIS_STOP_SPEED = 10.0`（cm/s）/ `DEBRIS_STILL_TIME = 0.2`（s）/ `DEBRIS_MAX_LIFE = 30.0`（s，兜底：掉出地图或一直滑动时强制定格）；`DropChunk` 的掉落记录 `Life` 换成 `Still = 0.0`；`ReceiveTick` 的 `bPhysicsOn` 分支新增 `UGCPhysicsUtility.GetLinearVelocity(item.Comp)`，速度平方低于阈值则 `item.Still += DeltaTime`、否则清零，`item.Still >= 0.2` 或 `item.Age >= 30` 时 `SetSimulatePhysics(comp, false)` 并出表。
  - API·L1：`UGCPhysicsUtility.GetLinearVelocity(Component, BoneName)` 返回 Vector、双端生效（LuaHelper 声明）；`SetSimulatePhysics` 文档写明「关闭后恢复为固定（运动学）状态」，故定格停在当前世界变换、不跳回原位。
  - 待办：PIE 实测 —— 碎片落地后约 0.5~1s 内定格（不再半空冻住）、被抛高的碎片掉到停住为止、定格瞬间不跳位不弹起；顺带确认 `GetLinearVelocity` 返回值 `X/Y/Z` 在 Lua 侧可读（本会话首次使用该 getter，仅 L1）。

- **6f4c38d3#1**（2026-12-07）：修「打蛋时掉的是准星左边那片」——准星射线起点由角色眼位改为真实相机位置。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `GetAimRay` 起点改为 `pawn.Controller.PlayerCameraManager:GetCameraLocation()`、方向用 `GetCameraRotation()`（取不到则回退 `pawn loc + 100Z` + `ControlRotation`）；新增常量 `AIM_TRACE_LEN = 1000`（`ATTACK_REACH` 700 仍作近战距离门），`TraceChunk` 的射线长度改用它。
  - 原因（L2 实测，客户端探针）：第三人称相机在角色眼位（pawn+100Z）后 222.8cm、右 25.0cm、上 70.5cm，而两者旋转完全一致（pitch 15.97 / yaw 64.69）→ 射线与准星平行但整体左移；同视线两条射线在蛋面差「25.0cm 左 + 10.8cm 上」（27cm，约 3.6°），一片约 70cm / 9°，故稳定偏到准星左侧隔壁那片。
  - API·实测：本引擎 Lua 里 `pc:GetPlayerCameraManager()` 不存在（nil），要用属性 `pc.PlayerCameraManager`；`pawn:GetActiveCameraLocation()` 在 DS 返回 (0,0,0) 不可用；DS 侧 `pawn.Controller.PlayerCameraManager:GetCameraLocation()/GetCameraRotation()` 与客户端差 <0.5cm（21783.00/28100.00/220.00 对 21782.72/28100.23/219.61）、旋转相同，故双端可共用同一取法。
  - 待办：PIE 实测 —— 热重载后点「测试2」生成新蛋，打准星正中的片应掉正中那片（`GIFT_PEEL idx` 与相机射线命中片一致）。本会话改完时代码未跑起来（PIE 当时已被停），尚未做端到端运行时验证。
  - 备注：与 `954f6943#2`（碎片停稳判定）落在同一文件、互不影响；`AIM_TRACE_LEN` 的 1000 = 700 + 相机后移 2.2m 的补偿与余量。

- **954f6943#3**（2026-12-07）：碎片停稳判定调参 —— `DEBRIS_STOP_SPEED` 10→5 cm/s、`DEBRIS_STILL_TIME` 0.2→2.0 s。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` 顶部两行常量（425/426）；判定逻辑本身与 `DEBRIS_MAX_LIFE = 30.0` 未动。
  - 备注：2s 窗口 + 5cm/s 门槛下，接触求解抖动会造成计时清零重算；若 PIE 里碎片「该停却一直不停」，先回调 `DEBRIS_STOP_SPEED` 到 8~10 或把 `DEBRIS_STILL_TIME` 降到 1.0，30s 兜底仍会强制关物理。
  - 另注：本轮写文件时该文件已含非本会话改动（新增 `AIM_TRACE_LEN = 1000.0`，较 #2 时多 15 行），未触碰。

- **a34e10e5#1**（2026-12-07）：修「打穿壳后仍进不去蛋里」——蛋胶囊对玩家放行。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— `SetupHitBody` 里给 `CollisionCylinder` 补 `comp:SetCollisionResponseToChannel(2, 0)`（Pawn→Ignore）；壳片收集 / 剥落 / 碎片物理未动。
  - 根因（L2 实测，客户端探针）：胶囊 r=350 / 半高 500 / `QueryAndPhysics` / Pawn=Block / Visibility=Ignore，是比壳面还外凸的实心圆柱（玩家高度处水平半径 234 vs 壳面 200，外凸 34cm；蛋心上方 200cm 处 346 vs 321）；同一高度扫 24 个方向，Pawn 通道 24/24 先命中 `CollisionCylinder` → 连打两层也进不去。
  - 待办：PIE 实测（用户自行启停）——同一格连打三层后走进洞，应不再被顶在壳外 25~35cm；完整蛋壳仍由壳片（对 Pawn 为 Block）挡人；碎片落地/不挡人表现应无变化。
  - 备注：单片洞约 70cm < 玩家胶囊直径 80cm（r=40），只打一片可能仍挤不进去；胶囊对 WorldDynamic/PhysicsBody 仍是 Block，碎片滑落时被它推开的可能未处理（见 dc68f90d#1/#2）。

- **954f6943#4**（2026-12-07）：碎片落地处理改为「只靠引擎 sleep」——不再手动关物理；低速判定只剩一个作用：疑似被别的碎片撑住时放行同类碰撞并结束跟踪。
  - 文件·符号：`Script/Blueprint/Prefabs/LevelEntities/BP_TextDamagableGift.lua` —— 常量改为 `DEBRIS_STOP_SPEED = 5.0`、`DEBRIS_STUCK_TIME = 0.5`、`DEBRIS_MAX_LIFE = 30.0`（只用于停止跟踪）、新增 `CH_PHYS = ECollisionChannel.ECC_PhysicsBody or 5`；`StartChunkPhysics` 在 `SetCollisionProfileName('BlockAll')` 之后补 `comp:SetCollisionObjectType(CH_PHYS)`；`ReceiveTick` 的低速分支改为「`Still >= 0.5s` → `SetCollisionResponseToChannel(CH_PHYS, 0)` + `WakeRigidBody()` + 出表」，删掉 `SetSimulatePhysics(comp, false)` 分支；`DropChunk` 记录仍是 `Still = 0.0`（不需要 `bFreed`）。
  - 前情（本轮前的实测诊断）：蛋顶极点片（`s000~s011` 一带）会压在蛋自身胶囊（半径 350 / 半高 500 / BlockAllDynamic）上不下落；同帧 A/B 中仅加 `IgnoreActorWhenMoving(蛋, true)` 的那片落到地面（pivot dz -974），另一片 dz 只 +17 卡住。另：单次 `SetSimulatePhysics(true)` 不重建刚体、不产生运动（3 片开物理 2.4s 后 z 仍精确 600.0），必须 off→on 重建。
  - 备注：本轮开工前文件里的常量已被别处改成 `DEBRIS_STOP_SPEED = 0.5 / DEBRIS_STILL_TIME = 5`，本轮按已确认方案写回 5.0 / 0.5；`SetCollisionObjectType` 与 `WakeRigidBody` 仅 L1（LuaHelper 有声明），PIE 已在验证前被关闭，未做 L2。
  - 待办：PIE 实测 —— 打掉碎片应正常下落；落在别的碎片上的片在 0.5s 低速后放行同类碰撞并滑落；落地片不再被手动定格、靠引擎 sleep，被撞会醒；碎片之间不再互相阻挡（可能视觉穿插）。
