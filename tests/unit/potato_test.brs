function potatoTestSuite() as object
    return { name: "potato", tests: [{ name: "allocationPlan", fn: potatoTest_plan }, { name: "preference", fn: potatoTest_preference }, { name: "catchUp", fn: potatoTest_catchUp }] }
end function

sub potatoTest_plan(t as object)
    cfg = ParseJson(ReadAsciiFile("pkg:/config/scene.json"))
    potato = reefPotatoFishPlan(cfg)
    assertEqual(t, potato.lanes.count(), 3, "one reef fish per lane")
    for each entry in potato.lanes
        assertEqual(t, entry.groups.count(), 1, "single species per lane")
        assertEqual(t, entry.groups[0].count, 1, "one individual")
    end for
    assertEqual(t, potato.school, invalid, "no day school")
    assertEqual(t, potato.nightSchool, invalid, "no night school")
    assertEqual(t, sceneCfgDensityPlan(cfg, "calm").school.count, 6, "leaving mode restores standard school")
    ids = []
    for each decor in cfg.decor
        if reefPotatoDecor(decor) then ids.push(decor.id)
    end for
    assertEqual(t, ids.count(), 2, "only two core textures")
    assertEqual(t, ids[0], "reefBackdrop", "visible base")
    assertEqual(t, ids[1], "sand_lip", "visible sand")
end sub

sub potatoTest_preference(t as object)
    store = settingsMemoryStore()
    assertEqual(t, settingsLoad(store).density, "normal", "normal on a new device")
    store.write("potatoMode", "off")
    store.write("density", "busy")
    assertEqual(t, settingsLoad(store).density, "busy", "old off setting keeps previous density")
    store.write("potatoMode", "on")
    store.write("digitalClock", "on")
    store.write("densityProfile", "bogus")
    plan = settingsApplyPlan(settingsLoad(store))
    assertEqual(t, plan.density, "potato", "valid legacy Potato wins over invalid canonical value")
    assertEqual(t, store.read("densityProfile"), "bogus", "loading does not write migration")
    assertEqual(t, plan.digitalClockEnabled, true, "keep optional clock")

    values = settingsLoad(store)
    values.clockFormat = "24h"
    settingsSave(store, values)
    assertEqual(t, store.read("densityProfile"), "potato", "changing an unrelated setting adopts resolved profile")
    assertEqual(t, settingsLoad(store).clockFormat, "24h", "clock format stays independent")
    values.density = "normal"
    settingsSave(store, values)
    assertEqual(t, settingsLoad(store).density, "normal", "new explicit selection wins on reload")
    assertEqual(t, store.read("potatoMode"), "on", "old toggle retained for rollback")
    assertEqual(t, store.read("density"), "busy", "old saved density retained for rollback")
    assertEqual(t, settingsStep("density", "potato", 1), "calm", "Potato to Low")
    assertEqual(t, settingsStep("density", "calm", 1), "normal", "Low to Medium")
    assertEqual(t, settingsStep("density", "normal", 1), "busy", "Medium to High")
    assertEqual(t, settingsStep("density", "busy", 1), "potato", "High wraps to Potato")
end sub

sub potatoTest_catchUp(t as object)
    sample = motionCatchUp(1000, 4, 0, 4, true)
    assertEqual(t, sample.target, 8, "long live gap has bounded work")
    assertEqual(t, sample.discarded, 992, "discard debt without skipping logical ticks")
    nextSample = motionCatchUp(1001, sample.target, sample.discarded, 4, true)
    assertEqual(t, nextSample.target, 9, "next callback advances normally")
    sample = motionCatchUp(1000, 4, 0, 240, false)
    assertEqual(t, sample.target, 244, "preview retains original cap")
    assertEqual(t, sample.discarded, 0, "preview timeline can catch up")
end sub
