' Unit tests for components/lib/settings.brs (P5.1).
' The registry tests use the real roRegistrySection("ReefTank") that brs-cli provides
' and restore the section's keys when done.

function settingsTestSuite() as object
    return {
        name: "settings"
        tests: [
            { name: "defaultsOnEmptyStore", fn: settingsTest_defaultsOnEmptyStore }
            { name: "roundTrip", fn: settingsTest_roundTrip }
            { name: "invalidStoredFallsBack", fn: settingsTest_invalidStoredFallsBack }
            { name: "partialStoreKeepsOtherDefaults", fn: settingsTest_partialStore }
            { name: "saveSanitisesInvalid", fn: settingsTest_saveSanitisesInvalid }
            { name: "stepWraps", fn: settingsTest_stepWraps }
            { name: "registryRoundTrip", fn: settingsTest_registryRoundTrip }
            { name: "applyPlanDefaults", fn: settingsTest_applyPlanDefaults }
            { name: "applyPlanMapsValues", fn: settingsTest_applyPlanMapsValues }
            { name: "applyPlanRejectsInvalid", fn: settingsTest_applyPlanRejectsInvalid }
            { name: "applyToScene", fn: settingsTest_applyToScene }
            { name: "clockFormat", fn: settingsTest_clockFormat }
            { name: "fishSpeedOptionsAndMapping", fn: settingsTest_fishSpeedOptionsAndMapping }
        ]
    }
end function

sub settingsTest_defaultsOnEmptyStore(t as object)
    v = settingsLoad(settingsMemoryStore())
    assertEqual(t, v.nightMode, "auto", "nightMode")
    assertEqual(t, v.density, "normal", "density")
    assertEqual(t, v.drift, "on", "drift")
end sub

sub settingsTest_fishSpeedOptionsAndMapping(t as object)
    store = settingsMemoryStore()
    assertEqual(t, settingsLoad(store).fishSpeed, "natural", "default speed setting")
    assertNear(t, settingsApplyPlan(settingsLoad(store)).fishSpeedMultiplier, 0.75, 0.00001, "natural multiplier")
    for each row in [["veryRelaxed", 0.25], ["relaxed", 0.5], ["natural", 0.75], ["active", 1.0]]
        values = settingsLoad(store)
        values.fishSpeed = row[0]
        saved = settingsSave(store, values)
        assertEqual(t, settingsLoad(store).fishSpeed, row[0], "persistent speed choice " + row[0])
        assertNear(t, settingsApplyPlan(saved).fishSpeedMultiplier, row[1], 0.00001, "speed multiplier " + row[0])
    end for
    assertEqual(t, settingsStep("fishSpeed", "natural", 1), "active", "natural to active")
    assertEqual(t, settingsStep("fishSpeed", "veryRelaxed", -1), "active", "reverse wraps")
    assertNear(t, settingsApplyPlan({ fishSpeed: "invalid" }).fishSpeedMultiplier, 0.75, 0.00001, "invalid setting defaults to natural")
end sub

sub settingsTest_roundTrip(t as object)
    store = settingsMemoryStore()
    settingsSave(store, { nightMode: "night", density: "busy", drift: "off" })
    v = settingsLoad(store)
    assertEqual(t, v.nightMode, "night", "nightMode")
    assertEqual(t, v.density, "busy", "density")
    assertEqual(t, v.drift, "off", "drift")
end sub

sub settingsTest_invalidStoredFallsBack(t as object)
    store = settingsMemoryStore()
    store.write("nightMode", "midnight")
    store.write("density", "BUSY")
    store.write("drift", "")
    v = settingsLoad(store)
    assertEqual(t, v.nightMode, "auto", "nightMode")
    assertEqual(t, v.density, "normal", "density")
    assertEqual(t, v.drift, "on", "drift")
end sub

sub settingsTest_partialStore(t as object)
    store = settingsMemoryStore()
    store.write("density", "calm")
    v = settingsLoad(store)
    assertEqual(t, v.density, "calm", "density")
    assertEqual(t, v.nightMode, "auto", "nightMode")
    assertEqual(t, v.drift, "on", "drift")
end sub

sub settingsTest_saveSanitisesInvalid(t as object)
    store = settingsMemoryStore()
    saved = settingsSave(store, { nightMode: "dusk", density: 5, drift: "off" })
    assertEqual(t, saved.nightMode, "auto", "saved nightMode")
    assertEqual(t, saved.density, "normal", "saved density")
    assertEqual(t, store.read("nightMode"), "auto", "stored nightMode")
    assertEqual(t, store.read("drift"), "off", "stored drift")
end sub

sub settingsTest_stepWraps(t as object)
    assertEqual(t, settingsStep("nightMode", "auto", 1), "day", "auto +1")
    assertEqual(t, settingsStep("nightMode", "night", 1), "auto", "night +1 wraps")
    assertEqual(t, settingsStep("density", "calm", -1), "potato", "calm -1 wraps")
    assertEqual(t, settingsStep("drift", "on", 1), "off", "on +1")
    assertEqual(t, settingsStep("drift", "off", 1), "on", "off +1 wraps")
    assertEqual(t, settingsStep("drift", "bogus", 1), "off", "invalid current counts as first")
end sub

sub settingsTest_applyPlanDefaults(t as object)
    plan = settingsApplyPlan(settingsLoad(settingsMemoryStore()))
    assertEqual(t, plan.density, "normal", "density")
    assertEqual(t, plan.drift, true, "drift")
    assertEqual(t, plan.nightMode, "auto", "nightMode")
end sub

sub settingsTest_applyPlanMapsValues(t as object)
    store = settingsMemoryStore()
    settingsSave(store, { nightMode: "night", density: "calm", drift: "off" })
    plan = settingsApplyPlan(settingsLoad(store))
    assertEqual(t, plan.density, "calm", "density")
    assertEqual(t, plan.drift, false, "drift")
    assertEqual(t, plan.nightMode, "night", "nightMode")
    assertEqual(t, settingsApplyPlan({ nightMode: "day", density: "busy", drift: "on" }).nightMode, "day", "day")
end sub

sub settingsTest_applyPlanRejectsInvalid(t as object)
    plan = settingsApplyPlan({ nightMode: "dusk", density: 5, drift: "maybe" })
    assertEqual(t, plan.density, "normal", "density")
    assertEqual(t, plan.drift, true, "drift")
    assertEqual(t, plan.nightMode, "auto", "nightMode")
    empty = settingsApplyPlan(invalid)
    assertEqual(t, empty.density, "normal", "invalid input density")
end sub

sub settingsTest_applyToScene(t as object)
    ' A stand-in for the ReefTank node: with and without the nightMode field.
    scene = {
        density: "normal", drift: true, fishSpeedMultiplier: 0.0, hasField: function(name as string) as boolean
            return m[name] <> invalid
        end function
    }
    store = settingsMemoryStore()
    settingsSave(store, { nightMode: "night", density: "calm", drift: "off", fishSpeed: "relaxed" })
    settingsApplyToScene(scene, store)
    assertEqual(t, scene.density, "calm", "density applied")
    assertEqual(t, scene.drift, false, "drift applied")
    assertNear(t, scene.fishSpeedMultiplier, 0.5, 0.00001, "fish swimming speed applied")
    assertEqual(t, scene.nightMode, invalid, "no nightMode field, none written")

    scene.nightMode = "auto"
    settingsApplyToScene(scene, store)
    assertEqual(t, scene.nightMode, "night", "nightMode applied when the field exists")
end sub

sub settingsTest_registryRoundTrip(t as object)
    section = settingsRegistryStore()
    keys = settingsKeys()
    keys.push("densityProfile")
    keys.push("potatoMode")
    saved = {}
    ' Preserve exact fixture state, including legacy and canonical raw keys.
    for each key in keys
        if section.exists(key) then saved[key] = section.read(key)
        section.delete(key)
    end for
    section.flush()
    assertEqual(t, settingsLoad(settingsRegistryStore()).density, "normal", "empty registry density")

    settingsSave(settingsRegistryStore(), { nightMode: "day", density: "calm", drift: "off" })
    v = settingsLoad(settingsRegistryStore())
    assertEqual(t, v.nightMode, "day", "nightMode")
    assertEqual(t, v.density, "calm", "density")
    assertEqual(t, v.drift, "off", "drift")

    for each key in keys
        section.delete(key)
        if saved.doesExist(key) then section.write(key, saved[key])
    end for
    section.flush()
end sub

sub settingsTest_clockFormat(t as object)
    store = settingsMemoryStore()
    assertEqual(t, settingsLoad(store).clockFormat, "device", "missing format uses device")
    for each value in ["device", "12h", "24h"]
        settingsSave(store, { clockFormat: value })
        assertEqual(t, settingsLoad(store).clockFormat, value, "format persists")
        assertEqual(t, settingsApplyPlan(settingsLoad(store)).clockFormat, value, "format maps to scene")
    end for
    store.write("clockFormat", "12-hour")
    assertEqual(t, settingsLoad(store).clockFormat, "device", "invalid stored format")
    assertEqual(t, settingsSave(store, { clockFormat: 24 }).clockFormat, "device", "non-string sanitized")
    assertEqual(t, settingsApplyPlan({ clockFormat: "bogus" }).clockFormat, "device", "invalid plan sanitized")
    assertEqual(t, settingsStep("clockFormat", "device", 1), "12h", "device to 12h")
    assertEqual(t, settingsStep("clockFormat", "12h", 1), "24h", "12h to 24h")
    assertEqual(t, settingsStep("clockFormat", "24h", 1), "device", "24h wraps to device")
    assertEqual(t, settingsStep("clockFormat", "device", -1), "24h", "reverse wraps")
    scene = {
        density: "normal", drift: true, clockFormat: "device", hasField: function(name as string) as boolean
            return m[name] <> invalid
        end function
    }
    settingsSave(store, { clockFormat: "24h" })
    settingsApplyToScene(scene, store)
    assertEqual(t, scene.clockFormat, "24h", "format applied when field exists")
end sub
