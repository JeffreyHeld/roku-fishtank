' Keep one existing individual per occupied calm lane, with no school, and
' skip optional effects before their nodes or textures can be allocated.
function reefPotatoFishPlan(cfg as object) as object
    plan = sceneCfgDensityPlan(cfg, "calm")
    for each entry in plan.lanes
        entry.groups = [{ species: entry.groups[0].species, count: 1 }]
    end for
    return { lanes: plan.lanes, school: invalid, nightSchool: invalid }
end function

function reefPotatoDecor(decor as object) as boolean
    return decor.id = "reefBackdrop" or decor.id = "sand_lip"
end function
