require "prefabutil"

local assets =
{
    Asset("ANIM", "anim/icemaker.zip"),
}

local prefabs =
{
    "collapse_small",
}

local function onhammered(inst, worker)
    if inst.components.burnable ~= nil and inst.components.burnable:IsBurning() then
        inst.components.burnable:Extinguish()
    end
    inst.components.lootdropper:DropLoot()
    local fx = SpawnPrefab("collapse_small")
    fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
    fx:SetMaterial("wood")
    inst:Remove()
end

local function onhit(inst)
    if not inst:HasTag("burnt") then
        inst.AnimState:PlayAnimation("hit")
    end
end

local function SpawnIce(inst)
    local pt = inst:GetPosition()
    pt.y=2
	inst.components.lootdropper:SpawnLootPrefab("ice", pt)
	inst.components.temperature:DoDelta(30)
	inst.AnimState:PlayAnimation("firing")
end

local function ChooseAnim(inst)
    local temp = inst.components.temperature.current
    if temp > 50 then
        temp=50
    elseif temp < 10 then
        temp=10
    end
    
    temp = math.floor(temp/10)

    inst.AnimState:OverrideSymbol("therm_temp_05","icemaker","therm_temp_0" .. tostring(temp))
end

local function CreateIce(inst,doer)
    print(inst.components.temperature.current)
    ChooseAnim(inst)
    if inst.components.temperature.current < 0 then
        for i=1,math.random(3) do
            inst:DoTaskInTime(math.random(), SpawnIce)
        end
    end
    
    --inst.components.activatable.inactive = true
end

local function onbuilt(inst)
    inst.AnimState:PlayAnimation("place")
    inst.AnimState:PushAnimation("idle", false)
    inst.SoundEmitter:PlaySound("dontstarve/common/winter_meter_craft")
end

local function onsave(inst, data)
    if inst.components.burnable ~= nil and inst.components.burnable:IsBurning() or inst:HasTag("burnt") then
        data.burnt = true
    end
end

local function onload(inst, data)
    if data ~= nil and data.burnt then
        inst.components.burnable.onburnt(inst)
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform() -- Coordenadas
    inst.entity:AddAnimState() -- Animações
    -- inst.entity:AddMiniMapEntity()
    inst.entity:AddSoundEmitter() --
    inst.entity:AddNetwork()

    MakeObstaclePhysics(inst, .4)

--    inst.MiniMapEntity:SetPriority(5)
--    inst.MiniMapEntity:SetIcon("cartographydesk.png")

    inst.AnimState:SetBank("icemaker")
    inst.AnimState:SetBuild("icemaker")
    inst.AnimState:PlayAnimation("idle")

    inst:AddTag("structure")

    -- MakeSnowCoveredPristine(inst)

    inst.entity:SetPristine()

    if not TheWorld.ismastersim then
        return inst
    end

    inst:AddComponent("inspectable")
    
    inst:ListenForEvent("onbuilt", onbuilt)
    
    inst:AddComponent("lootdropper")
    inst:AddComponent("workable")
    inst.components.workable:SetWorkAction(ACTIONS.HAMMER)
    inst.components.workable:SetWorkLeft(4)
    inst.components.workable:SetOnFinishCallback(onhammered)
    inst.components.workable:SetOnWorkCallback(onhit)
    
    --inst:AddComponent("activatable")
    --inst.components.activatable.OnActivate = CreateIce
    --inst.components.activatable.inactive = true
    
    inst:AddComponent("temperature")
    inst.components.temperature.current = TheWorld.state.temperature
    inst.components.temperature.inherentinsulation = 0  --TUNING.INSULATION_MED
    inst.components.temperature.inherentsummerinsulation = 0 -- TUNING.INSULATION_MED
    
    inst.task = inst:DoPeriodicTask(3, CreateIce)
    
    MakeLargeBurnable(inst, nil, nil, true)
    MakeLargePropagator(inst)
    

    inst.OnSave = onsave 
    inst.OnLoad = onload

    ChooseAnim(inst)

    return inst
end

return Prefab("icemaker", fn, assets, prefabs),
    MakePlacer("icemaker_placer", "icemaker", "icemaker", "idle")
