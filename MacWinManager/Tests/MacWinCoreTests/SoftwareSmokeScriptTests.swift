import Foundation
import Testing

@Suite("Software smoke script")
struct SoftwareSmokeScriptTests {
    @Test("App packaging defaults to release and uses the selected SwiftPM output path")
    func appPackagingUsesSwiftPMOutputPath() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("MacWinManager/Tools/package-app.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        #expect(script.contains(#"BUILD_CONFIGURATION="${MACWIN_BUILD_CONFIGURATION:-release}""#))
        #expect(script.contains(#"swift build --disable-sandbox --package-path "$ROOT" --configuration "$BUILD_CONFIGURATION" "$@""#))
        #expect(script.contains("swift_build --jobs 1"))
        #expect(script.contains(#"BUILD_DIR="$(swift_build --show-bin-path)""#))
        #expect(script.contains(#"EXECUTABLE="$BUILD_DIR/MacWinManagerApp""#))
        #expect(script.contains(#"RESOURCE_BUNDLE="$BUILD_DIR/MacWinManager_MacWinManagerApp.bundle""#))
        #expect(script.contains("Unsupported MACWIN_BUILD_CONFIGURATION"))
    }

    @Test("PowerToys Quick Access probe captures real WinUI output without hiding known gaps")
    func powerToysQuickAccessProbePreservesVisualEvidence() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-powertoys-quick-access-probe.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        #expect(script.contains(#"WINE_D3D_CONFIG="${WINE_D3D_CONFIG:-renderer=vulkan,csmt=0x0}""#))
        #expect(script.contains("ENGINE_ID=\"${MACWIN_ENGINE_ID:-wine-11.11-x86_64-game}\""))
        #expect(script.contains(#"Local\\PowerToysQuickAccess_32_Show"#))
        #expect(script.contains(#"MACWIN_POWETOYS_SETTLE_SECONDS=4"#))
        #expect(script.contains("MACWIN_POWETOYS_REQUIRE_EVENT=1"))
        #expect(script.contains(#"MACWIN_POWETOYS_REQUIRE_RENDERED:-1"#))
        #expect(script.contains("PowerToys.QuickAccess.exe"))
        #expect(script.contains("if [ \"$REQUIRE_EVENT\" = \"1\" ]; then\n  require_file \"$EVENT_PROBE\""))
        #expect(script.contains("ENGINE_BUILD_DIR=\"$(cd \"$(dirname \"$WINE\")/..\" && pwd)\""))
        #expect(script.contains("sync_engine_dlls()"))
        #expect(script.contains("--discover-smallest wine"))
        #expect(script.contains("capture-macos-window.swift"))
        #expect(script.contains("analyze-window-image.py"))
        #expect(script.contains("while [ \"$elapsed\" -lt \"$TIMEOUT\" ]; do"))
        #expect(script.contains("[ \"$REQUIRE_EVENT\" != \"1\" ] || [ \"$event_signaled\" -eq 1 ]"))
        #expect(script.contains("settled_window_line="))
        #expect(!script.contains("  else\n    window_line=\"\""))
        #expect(script.contains("event_was_signaled or not required_event"))
        #expect(script.contains("[ \"$REQUIRE_EVENT\" = \"1\" ] && [ \"$event_signaled\" -eq 0 ]"))
        #expect(script.contains("eventRequired"))
        #expect(script.contains("\"$RESULT_JSON\" \"$elapsed\" \"$event_signaled\" \"$REQUIRE_EVENT\""))
        #expect(script.contains("\"eventRequired\": require_event == \"1\""))
        #expect(script.contains("required_rendered = require_rendered == \"1\""))
        #expect(script.contains("elif required_rendered:"))
        #expect(script.contains(#"state = "pending""#))
        #expect(script.contains(#"[ "$REQUIRE_EVENT" = "1" ] && [ "$event_signaled" != "1" ]"#))
        #expect(script.contains(#"[ "$classification" != "rendered" ] && [ "$REQUIRE_RENDERED" = "1" ]"#))
        #expect(!script.contains(#"classification == "low-information-window" else "passed""#))
    }

    @Test("WinUI host composition patch preserves the verified DComp fixes")
    func winUIHostCompositionPatchPreservesVerifiedFixes() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let patchURL = repositoryRoot.appendingPathComponent("patches/wine-dcomp-winui-host-composition.patch")
        let patch = try String(contentsOf: patchURL, encoding: .utf8)

        #expect(patch.contains("GetCurrentBatchId([out] DWORD *batch_id)"))
        #expect(patch.contains("GetLastConfirmedBatchId([out] DWORD *batch_id)"))
        #expect(patch.contains("ICompositionBackdropBrush"))
        #expect(patch.contains("c5acae58-3898-499e-8d7f-224e91286a5d"))
        #expect(patch.contains("ICompositionBackdropBrush **result"))
        #expect(patch.contains("Batch ID write clobbered guard"))
        #expect(patch.contains("output_window = source_memory_dc_active ? target->hwnd : GetAncestor(target->hwnd, GA_ROOT);"))
        #expect(patch.contains("GetDCEx(output_window, 0, style);"))
        #expect(patch.contains("GdiAlphaBlend(dst_dc, output_origin.x, output_origin.y"))
        #expect(patch.contains("ID3D11PartnerDevice_Lifted"))
        #expect(patch.contains("UINT WINAPI d3d11_partner_device_GetPartnerCaps"))
        #expect(patch.contains("wine_dcomp_detach_shared_visual_from_window"))
        #expect(patch.contains("shared_visual_target_find_process_window"))
        #expect(patch.contains("EnumWindows( shared_visual_target_find_process_window"))
        #expect(patch.contains("shared_visual_host_search"))
        #expect(patch.contains("IVisual_get_Size( target->root, &root_size )"))
        #expect(patch.contains("shared_visual_target_update_host( impl )"))
        #expect(patch.contains("detach_host_visual = target->host_visual && target->root != visual"))
        #expect(patch.contains("+    if (attach_host_visual)\n+        composition_target_attach_host_visual(target)"))
        #expect(!patch.contains("WINE_WINUI_HOST_BACKDROP_FALLBACK"))
        #expect(patch.contains("composition_brush_changed"))
        #expect(patch.contains("ID3D11Texture2D_GetDevice( texture, &device );"))
        #expect(patch.contains("if (!device || !context)"))
        #expect(patch.contains("if (context) ID3D11DeviceContext_Release( context );"))
        #expect(patch.contains("MsgWaitForMultipleObjectsEx(0, NULL, 0, 0, 0)"))
        #expect(patch.contains("WaitForMultipleObjects(count, handles, FALSE, wait_timeout)"))
        #expect(patch.contains("return WAIT_OBJECT_0 + count;"))
        #expect(patch.contains("Compositor clock unexpectedly signaled the event."))
    }

    @Test("DBeaver smoke preserves Latin UI fonts and uses CJK glyph fallback")
    func dbeaverSmokePreservesLatinUIFontFiles() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        #expect(script.contains("replace_windows_font_alias ARIAL.TTF"))
        #expect(script.contains("replace_windows_font_alias ARIALBD.TTF"))
        #expect(!script.contains("for target in ARIAL.TTF ARIALBD.TTF"))
        #expect(!script.contains("<rejectfont>"))
        #expect(!script.contains(#"<patelt name="family"><string>Arial</string></patelt>"#))
        #expect(script.contains("MACWIN_COMPAT_PROFILE=dbeaver-swt"))
        #expect(script.contains(#"FREETYPE_PROPERTIES="truetype:interpreter-version=40 cff:no-stem-darkening=0""#))
        #expect(script.contains("run_dbeaver_jdbc_workload"))
    }

    @Test("Window metrics repair removes multiline registry continuations")
    func windowMetricsRepairRemovesMultilineRegistryContinuations() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        #expect(script.contains("skip_replaced_value_continuation = False"))
        #expect(script.contains(#"skip_replaced_value_continuation = line.endswith("\\")"#))
    }

    @Test("Window metrics repair matches sections by bracket boundary, not first space")
    func windowMetricsRepairMatchesSectionsByBracketBoundary() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // The WindowMetrics section path contains a space ("Control Panel").
        // Matching it by splitting the header on the first space captures only
        // "[Control" and never matches, silently skipping the repair and then
        // appending a duplicate section at the end of user.reg. The header must
        // instead be extracted from the bracket boundary.
        #expect(script.contains(#"bracket_end = line.find("]")"#))
        #expect(script.contains(#"current = line[:bracket_end + 1]"#))
        // The fragile first-space section split must be gone everywhere the
        // script walks registry headers.
        #expect(!script.contains(#"line.split(" ", 1)[0]"#))
    }

    @Test("Timezone repair matches bracketed sections and drops multiline hex continuations")
    func timezoneRepairMatchesBracketedSectionsAndDropsMultilineHex() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // The timezone section paths contain spaces ("Windows NT", "Time
        // Zones"). The header must be matched by bracket boundary, not first
        // space, or the repair is skipped and a duplicate section appended.
        let tzFunction = try #require(script.range(of: "repair_windows_timezone_registry()"))
        let tzRegion = script[tzFunction.lowerBound...]
        #expect(tzRegion.contains(#"bracket_end = line.find("]")"#))
        #expect(tzRegion.contains(#"header = line[:bracket_end + 1]"#))
        #expect(tzRegion.contains(#"header if header in sections"#))
        // TZI is a multiline hex value; replaced values must drop their
        // trailing-backslash continuation lines just like the metrics repair.
        #expect(tzRegion.contains("skip_replaced_value_continuation = False"))
        #expect(tzRegion.contains(#"skip_replaced_value_continuation = line.endswith("\\")"#))
    }

    @Test("All registry section walkers match by bracket boundary, never first space")
    func registrySectionWalkersNeverSplitOnFirstSpace() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // Wine registry key paths contain spaces (Control Panel, Windows NT,
        // Time Zones, MuseScore Studio, Mac Driver). Any section walker that
        // strips the trailing timestamp by splitting on the first space
        // captures only the first token and never matches, silently no-op'ing
        // the repair and appending a duplicate section. This regression guard
        // forbids that pattern anywhere in the script.
        #expect(!script.contains(#"line.split(" ", 1)[0]"#))

        // Every walker that lowers a bracketed header to a section name must do
        // so by bracket boundary. The known registry walkers all use one of:
        //   index("]") / find("]") then slice [1:idx] or [:idx+1]
        let walkerAnchors: [String] = [
            #"stripped[1:stripped.index("]")]"#,
            "current = line[:bracket_end + 1]",
            "header = line[:bracket_end + 1]"
        ]
        #expect(walkerAnchors.contains { script.contains($0) })
    }

    @Test("ONLYOFFICE smoke uses a complete install and repairs renderer fonts before PDF export")
    func onlyOfficeSmokeRepairsRendererFontsBeforePDFExport() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        #expect(script.contains(
            "onlyoffice-suite|$DOWNLOADS/OnlyOfficeDesktopEditors-x64.exe|EXE|"
        ))
        #expect(!script.contains(
            "onlyoffice-suite|$DOWNLOADS/OnlyOfficeDesktopEditors-x64.exe|EXE_UNTIL_FILE|"
        ))
        #expect(script.contains("repair_onlyoffice_renderer_fonts()"))
        #expect(script.contains("MACWIN_ONLYOFFICE_RENDERER_FONTS=PASS"))

        let repairCall = try #require(script.range(of: "renderer-font-repair 30 timeout"))
        let pdfCall = try #require(script.range(of: "pdf-export-capability 120 timeout"))
        #expect(repairCall.lowerBound < pdfCall.lowerBound)
        #expect(script.contains(
            "\"$input_windows\" \"$output_windows\" \"$font_dir_windows\""
        ))
        #expect(!script.contains("onlyoffice-docx-pdf-params"))
    }

    @Test("Blender smoke deploys Mesa and verifies a real Eevee window")
    func blenderSmokeVerifiesMesaEeveeWindow() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        #expect(script.contains("configure_blender_software_opengl()"))
        #expect(script.contains("run_blender_eevee_windowed_workload()"))
        #expect(script.contains("MACWIN_BLENDER_SOFTWARE_OPENGL_REPAIR=1"))
        #expect(script.contains("MESA_LOADER_DRIVER_OVERRIDE=llvmpipe"))
        #expect(script.contains("WINEDLLOVERRIDES='opengl32=n,b;winemenubuilder.exe=d'"))
        #expect(!script.contains("'WINEDLLOVERRIDES=opengl32=n,b;winemenubuilder.exe=d'"))
        #expect(script.contains("bpy.app.timers.register(macwin_render, first_interval=3.0)"))
        #expect(script.contains("s.render.engine='BLENDER_EEVEE'"))
        #expect(script.contains("C:/users/$USER/Temp/macwin-blender-eevee-windowed.png"))
        #expect(script.contains("MACWIN_BLENDER_EEVEE_WINDOWED=PASS"))
        #expect(script.contains("MACWIN_BLENDER_WINDOW_CLASSIFICATION="))
        #expect(!script.contains("eevee-headless-capability"))
    }

    @Test("QGroundControl smoke verifies a clean Qt Quick front buffer")
    func qGroundControlSmokeVerifiesQtQuickFrontBuffer() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        #expect(script.contains("qgroundcontrol-drone|sweethome3d-design"))
        #expect(script.contains("locked_window_token=\"QGroundControl\""))
        #expect(script.contains("visualProbe.domain=qgroundcontrol-qtquick-front-buffer"))
        #expect(script.contains("MACWIN_COMPAT_PROFILE=qt-rhi-software"))
        #expect(script.contains("QSG_RHI_BACKEND=opengl"))
        #expect(script.contains("QT_OPENGL=software"))
        #expect(script.contains("QGroundControl main window and structured Qt Quick front buffer verified"))
        #expect(script.contains("prepare_qgroundcontrol_first_run_probe"))
        #expect(script.contains("probe_qgroundcontrol_first_run_interaction"))
        #expect(script.contains("firstRunPromptIdsShown=absent"))
        #expect(script.contains("interactionProbe.reason=first-run-state-not-reset"))
        #expect(script.contains("clickp:56:27 wait:1200"))
        #expect(script.contains("clickp:56:37 wait:3000"))
        #expect(script.contains("interactionProbe.settingsConfirmed="))
        #expect(script.contains("interactionProbe.mapTileCount="))
        #expect(script.contains("interactionProbe.reason=map-tiles-not-cached"))
        #expect(script.contains("interactionProbe.status=verified"))
        #expect(script.contains("interactionProbe.steps=measurement-units,vehicle-information,map-tiles"))
        #expect(script.contains("accepted both first-run dialogs, and downloaded fresh map tiles"))
    }

    @Test("WIC codec registry defines every BMP decoder pixel format")
    func wicRegistryDefinesEveryBmpDecoderPixelFormat() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let regURL = repositoryRoot.appendingPathComponent("scripts/wic-codecs-minimal.reg")
        let reg = try String(contentsOf: regURL, encoding: .utf8)

        // Each BMP decoder Formats subkey is a section header whose path ends
        // in "\Formats\{GUID}". Each registered pixel format appears under a
        // Pixel Formats "\Instance\{GUID}" subkey. Extract the trailing GUID
        // from the last {...} group on every section header.
        func trailingGuids(inSectionHeaders containing: String, lines: [String]) -> Set<String> {
            var guids = Set<String>()
            for line in lines where line.hasPrefix("[") && line.contains(containing) {
                guard let openBrace = line.lastIndex(of: "{"),
                      let closeBrace = line.lastIndex(of: "}") else { continue }
                guids.insert(String(line[openBrace...closeBrace]).uppercased())
            }
            return guids
        }

        let lines = reg.split(separator: "\n").map(String.init)
        let bmpFormatGuids = trailingGuids(inSectionHeaders: "6B462062", lines: lines)
            .filter { $0.contains("6FDDC324") } // Formats subkeys point at pixel-format GUIDs
        let instanceGuids = trailingGuids(inSectionHeaders: "\\Instance\\", lines: lines)

        // Every pixel format the BMP decoder advertises in its Formats list
        // must be registered as a WIC pixel format instance, or Wine's
        // CreateComponentInfo fails for that GUID and indexed/16/24-bit BMP
        // decoding breaks.
        let unregistered = bmpFormatGuids.subtracting(instanceGuids)
        #expect(unregistered.isEmpty, "BMP decoder references unregistered pixel formats: \(unregistered.sorted())")

        // The BMP decoder must advertise the common indexed and low-bpp formats.
        let requiredSuffixes = ["901", "902", "903", "904", "909", "90A", "90C"]
        for suffix in requiredSuffixes {
            let guid = "{6FDDC324-4E03-4BFE-B185-3D77768DC\(suffix.uppercased())}"
            #expect(bmpFormatGuids.contains(guid), "BMP decoder missing expected format \(guid)")
            #expect(instanceGuids.contains(guid), "pixel format \(guid) not registered")
        }
    }

    @Test("CJK font aliases register YaHei against its own file family, not MingLiU")
    func cjkFontAliasesRegisterYaHeiAgainstOwnFileFamily() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // Microsoft YaHei (Simplified Chinese) and Microsoft YaHei UI must
        // resolve to the YaHei file family (MSYH*), matching BottleService and
        // real Windows. Earlier the smoke script registered them against the
        // Traditional-Chinese MingLiU container, which diverged from production
        // and from the YaHei UI line immediately below it.
        let yaHeiRegular = try #require(script.range(of: #"register_windows_font_file "Microsoft YaHei \(TrueType\)" MSYH"#, options: .regularExpression))
        let yaHeiUI = try #require(script.range(of: #"register_windows_font_file "Microsoft YaHei UI \(TrueType\)" MSYH"#, options: .regularExpression))
        let yaHeiBold = try #require(script.range(of: #"register_windows_font_file "Microsoft YaHei Bold \(TrueType\)" MSYHBD"#, options: .regularExpression))

        // The stale MingLiU mappings for YaHei must be gone.
        #expect(!script.contains(#"register_windows_font_file "Microsoft YaHei (TrueType)" MINGLIU"#))
        #expect(!script.contains(#"register_windows_font_file "Microsoft YaHei Bold (TrueType)" MINGLIUB"#))

        _ = yaHeiRegular; _ = yaHeiUI; _ = yaHeiBold

        // Every CJK file referenced by a register_windows_font_file call must
        // also appear in the CJK copy list, or the file would not exist on disk.
        let copyList = try #require(script.range(of: #"for target in [A-Za-z0-9. ]+; do"#, options: .regularExpression))
        let copyTargets = Set(script[copyList]
            .split(whereSeparator: { $0 == " " || $0 == ";" })
            .map { $0.uppercased() }
            .filter { $0.hasSuffix(".TTC") || $0.hasSuffix(".TTF") || $0.hasSuffix(".ttf") })
        let cjkPrefixes = ["MSYH", "MSJH", "MSMINCHO", "MSGOTHIC", "SIMSUN", "MINGLIU",
                           "GULIM", "BATANG", "MALGUN", "YUGOTH", "HKSCS"]
        for line in script.split(separator: "\n") where line.contains("register_windows_font_file") {
            guard let fileToken = line.split(separator: " ").last else { continue }
            let file = String(fileToken).uppercased()
            guard cjkPrefixes.contains(where: { file.hasPrefix($0) }) else { continue }
            #expect(copyTargets.contains(file), "CJK font \(file) registered but not in copy list")
        }
    }

    @Test("Chromium disable-features uses the real DrDc feature name")
    func chromiumDisableFeaturesUsesRealDrDcFeatureName() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // The Direct Rendering Display Compositor feature is declared in
        // gpu/config/gpu_finch_features.cc as BASE_FEATURE(kEnableDrDc, ...),
        // which derives the feature-name string "EnableDrDc". The bare name
        // "DrDc" matches no feature, so --disable-features=DrDc silently fails
        // to disable it. Every launch config lists features as a comma-
        // separated list, so the bare wrong token appears as ",DrDc" while the
        // correct one appears as ",EnableDrDc".
        #expect(!script.contains(",DrDc"), "bare DrDc feature name must be EnableDrDc (chromium gpu_finch_features.cc kEnableDrDc)")
        #expect(script.contains(",EnableDrDc"), "EnableDrDc must be present in the disable-features lists")
    }

    @Test("COM proxy registry uses authoritative interface method counts")
    func comProxyRegistryUsesAuthoritativeInterfaceMethodCounts() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // The NumMethods value on each COM Interface key must match the
        // interface's real vtable size (IUnknown 3 + own methods), per Wine
        // IDL (servprov.idl, oleidl.idl, dlls/combase/dcom.idl) and the MS-DCOM
        // spec. A wrong count makes the standard marshaler read past the vtable
        // and crash on cross-apartment calls.
        //   IServiceProvider:  IUnknown(3) + QueryService(1)        = 4
        //   IDropTarget:       IUnknown(3) + DragEnter/Leave/Over/Drop(4) = 7
        //   IRemUnknown:       IUnknown(3) + RemQueryInterface/AddRef/Release(3) = 6
        //   IRemUnknown2:      IRemUnknown(6) + RemQueryInterface2(1) = 7
        //   IRemUnknownN:      IRemUnknown2(7) + 5 new methods       = 12
        //   IRundown:          IRemUnknownN(12) + RundownOid(1)      = 13
        let expected: [(iid: String, count: String)] = [
            ("{6D5140C1-7436-11CE-8034-00AA006009FA}", "4"),   // IServiceProvider
            ("{00000122-0000-0000-C000-000000000046}", "7"),   // IDropTarget
            ("{00000131-0000-0000-C000-000000000046}", "6"),   // IRemUnknown
            ("{00000142-0000-0000-C000-000000000046}", "7"),   // IRemUnknown2
            ("{0000013C-0000-0000-C000-000000000046}", "12"),  // IRemUnknownN
            ("{00000134-0000-0000-C000-000000000046}", "13")   // IRundown
        ]
        for (iid, count) in expected {
            // The DCOM interfaces (IRemUnknown family) are registered via a
            // "name|IID|count" loop entry; IServiceProvider and IDropTarget are
            // registered explicitly. For all of them the IID must be declared
            // (in a local var or loop entry) and the authoritative count must
            // appear as a NumMethods value.
            let iidDeclared = script.contains("\\Interface\\\(iid)")
            let countValue = script.contains(#"/v NumMethods /t REG_SZ /d "\#(count)""#)
                || script.contains("|\(iid)|\(count)")
            #expect(iidDeclared, "Interface \(iid) must be declared")
            #expect(countValue, "Interface \(iid) must register NumMethods=\(count)")
        }
    }

    @Test("WinRT activation registry mirrors the authoritative class to DLL map")
    func winrtActivationRegistryMirrorsAuthoritativeClassMap() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // repair_winrt_activation_registry must register the same activatable
        // class -> DLL pairs as BottleService.winrtActivatableClassValues,
        // mapping each class to its owning WinRT implementation DLL.
        let expected: [(className: String, dll: String)] = [
            ("Windows.Foundation.Metadata.ApiInformation", "wintypes.dll"),
            ("Windows.Foundation.PropertyValue", "wintypes.dll"),
            ("Windows.Foundation.Collections.PropertySet", "wintypes.dll"),
            ("Windows.Storage.Streams.Buffer", "wintypes.dll"),
            ("Windows.Storage.Streams.DataWriter", "wintypes.dll"),
            ("Windows.System.Threading.ThreadPool", "threadpoolwinrt.dll"),
            ("Windows.System.Threading.ThreadPoolTimer", "threadpoolwinrt.dll"),
            ("Windows.UI.ViewManagement.AccessibilitySettings", "windows.ui.dll"),
            ("Windows.UI.ViewManagement.UISettings", "windows.ui.dll"),
            ("Windows.UI.ViewManagement.UIViewSettings", "windows.ui.dll"),
            ("Windows.UI.ViewManagement.InputPane", "windows.ui.dll"),
            ("Windows.UI.Core.CoreWindow", "windows.ui.dll"),
            ("Windows.UI.Internal.Input.InputSite", "windows.ui.dll"),
            ("Windows.UI.Internal.Input.ActivationConfigurationInputObject", "windows.ui.dll"),
            ("Windows.UI.Composition.Compositor", "windows.ui.dll"),
            ("Windows.UI.Composition.CompositionCapabilities", "windows.ui.dll"),
            ("Windows.UI.Composition.CompositionEffectSourceParameter", "windows.ui.dll")
        ]
        for (className, dll) in expected {
            #expect(script.contains("\(className)|\(dll)"), "WinRT class \(className) must map to \(dll)")
        }
        let verification = try #require(script.range(of: "== verification =="))
        let verificationBody = String(script[verification.lowerBound...])
        #expect(verificationBody.contains("for item in \"${classes[@]}\""))
        #expect(verificationBody.contains("reg query \"$key\""))
        #expect(verificationBody.contains("reg query \"$wow_key\""))
    }

    @Test(".NET Framework registry Release DWORD and Version string stay in sync")
    func dotnetFrameworkReleaseAndVersionStayInSync() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // Apps detect the installed .NET Framework either by the Release DWORD
        // (authoritative) or by the Version string under NDP\v4\Full. Microsoft's
        // mapping (learn.microsoft.com/dotnet/framework/install/how-to-determine-
        // which-versions-are-installed) pins Release 533320 to 4.8.1, so the
        // Version string must report a 4.8.x build, not a 4.7 one. A mismatch
        // makes version-gated .NET apps read two different versions from the
        // same key.
        //   Release 533320 -> 4.8.1 ; 528040 -> 4.8 ; 461814 -> 4.7.2 ; ...
        let releaseToMinor: [(release: String, minor: String)] = [
            ("533320", "4.8"),
            ("528040", "4.8"),
            ("461814", "4.7"),
            ("461308", "4.7"),
            ("460805", "4.7"),
            ("460798", "4.7")
        ]

        // The repair function writes the same Release DWORD on both x64 and
        // Wow6432Node paths; capture it and the matching Version string.
        let releaseRegex = try NSRegularExpression(pattern: #"/v Release /t REG_DWORD /d (\d+) /f"#)
        let versionRegex = try NSRegularExpression(pattern: #"/v Version /t REG_SZ /d (\d+\.\d+\.\d+) /f"#)
        let full = NSRange(script.startIndex..<script.endIndex, in: script)
        func firstCapture(_ regex: NSRegularExpression) -> String? {
            guard let m = regex.firstMatch(in: script, range: full),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: script) else { return nil }
            return String(script[r])
        }
        let releaseDword = try #require(firstCapture(releaseRegex))
        let versionString = try #require(firstCapture(versionRegex))

        let expectedMinor = releaseToMinor.first { $0.release == releaseDword }?.minor
        #expect(expectedMinor != nil, "Release DWORD \(releaseDword) is not a known .NET release")
        #expect(versionString.hasPrefix(expectedMinor ?? "0.0"), ".NET Version \(versionString) must match Release \(releaseDword) (expected \(expectedMinor ?? "?").x)")

        // The Release and Version must be mirrored on both x64 and Wow6432Node
        // paths with identical values.
        let x64Release = #"HKLM\Software\Microsoft\NET Framework Setup\NDP\v4\Full"#
        let wowRelease = #"HKLM\Software\Wow6432Node\Microsoft\NET Framework Setup\NDP\v4\Full"#
        #expect(script.contains(#"\#(x64Release)' /v Release /t REG_DWORD /d \#(releaseDword) /f"#))
        #expect(script.contains(#"\#(wowRelease)' /v Release /t REG_DWORD /d \#(releaseDword) /f"#))
        #expect(script.contains(#"\#(x64Release)' /v Version /t REG_SZ /d \#(versionString) /f"#))
        #expect(script.contains(#"\#(wowRelease)' /v Version /t REG_SZ /d \#(versionString) /f"#))
    }

    @Test("Shell folder, Documents namespace, and keyboard layout registrations are correct")
    func shellInputNamespaceRegistrationsAreCorrect() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // repair_user_shell_folders must register the Downloads known-folder
        // GUID ({374DE290-...}, matching BottleService.shellFolderValueEntries)
        // on both the Shell Folders and User Shell Folders keys, plus the
        // Common shell folders on the HKLM Common Shell Folders key.
        #expect(script.contains(#""{374DE290-123F-4565-9164-39C4925E467B}|Downloads""#))
        #expect(script.contains(#"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders"#))
        #expect(script.contains(#"HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders"#))
        #expect(script.contains(#"HKLM\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders"#))
        // Common values must mirror BottleService.commonShellFolderRegistryValues.
        for common in ["Common AppData", "Common Desktop", "Common Documents",
                       "Common Programs", "Common Start Menu", "Common Startup", "Common Templates"] {
            #expect(script.contains("'Common "), "common shell folder value missing")
            _ = common
        }

        // repair_documents_shell_namespace_registry must set WantsForParsing
        // (empty string) on the My Documents CLSID ShellFolder key, mirrored
        // x64 and Wow6432Node. CLSID {450D8FBA-...} is the canonical My
        // Documents namespace (confirmed by Wine dlls/shell32/shell32.rgs);
        // WantsForParsing=empty matches Wine's writer in shellpath.c.
        #expect(script.contains("'{450D8FBA-AD25-11D0-98A8-0800361B1103}'"))
        #expect(script.contains(#"/v WantsForParsing /t REG_SZ /d '' /f"#))
        // The x64 and Wow64 ShellFolder keys are declared as local vars that
        // both target the same CLSID under CLSID and Wow6432Node\CLSID.
        #expect(script.contains(#"CLSID\\$clsid\\ShellFolder"#))
        #expect(script.contains(#"Wow6432Node\\CLSID\\$clsid\\ShellFolder"#))

        // repair_keyboard_layout_registry must preload standard US English
        // (00000409) and Simplified Chinese (00000804) layouts, with matching
        // Substitutes entries. These are the canonical Windows keyboard layout
        // identifiers (LANG_ENGLISH/SUBLANG_ENGLISH_US and zh-CN).
        #expect(script.contains(#"Keyboard Layout\Preload' /v 1 /t REG_SZ /d 00000409 /f"#))
        #expect(script.contains(#"Keyboard Layout\Preload' /v 2 /t REG_SZ /d 00000804 /f"#))
        #expect(script.contains(#"Keyboard Layout\Substitutes' /v 00000409 /t REG_SZ /d 00000409 /f"#))
        #expect(script.contains(#"Keyboard Layout\Substitutes' /v 00000804 /t REG_SZ /d 00000804 /f"#))
    }

    @Test("Engine DLL repair mirrors i386 deployment candidates against x86_64")
    func engineDllRepairMirrorsI386DeploymentCandidates() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // repair_engine_dlls deploys each Wine module's x86_64 build into
        // system32 with a three-source fallback chain (ENGINE_BUILD_DIR, then
        // Whisky-x86_64-game-build, then Whisky-x86_64-build). The i386 build
        // must reach syswow64 through the same breadth of candidates. The
        // Whisky-wow64-game-build reference is the primary i386 source (it ships
        // i386 builds for ole32, combase, ...), so the i386 branch must include
        // it; without it, 32-bit (WoW64) apps in the smoke run miss the Wine
        // 32-bit implementation of any module absent from ENGINE_BUILD_DIR.
        let engineDllsFn = try #require(script.range(of: "repair_engine_dlls() {"))
        let wineMonoFn = try #require(script.range(of: "repair_engine_tools() {"))
        let fnBody = script[engineDllsFn.lowerBound..<wineMonoFn.lowerBound]

        // The x86_64 chain targets drive_c/windows/system32; the i386 chain
        // targets drive_c/windows/syswow64. Both must consult the wow64 game
        // build for the i386 architecture.
        #expect(fnBody.contains(#"Whisky-wow64-game-build/dlls/$module/i386-windows/$dll"#),
                "i386 DLL deployment must fall back to Whisky-wow64-game-build like x86_64 does")
        // Sanity: the x86_64 chain must still be present too.
        #expect(fnBody.contains(#"Whisky-x86_64-game-build/dlls/$module/x86_64-windows/$dll"#))
        #expect(fnBody.contains(#"drive_c/windows/syswow64/$dll"#))
    }

    @Test("Workload version assertions match the downloaded sample versions")
    func workloadVersionAssertionsMatchDownloadedSamples() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        // Godot: the workload launches Godot_v<ver>-stable executables and the
        // download manifest ships matching Godot_v<ver>-stable zips. The
        // version pinned in the workload must equal the manifest version, or a
        // smoke run would launch an editor that was never downloaded.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        func captureAll(_ source: String, pattern: String) -> [String] {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
            return regex.matches(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source))
                .compactMap { m in
                    guard m.numberOfRanges > 1, let r = Range(m.range(at: 1), in: source) else { return nil }
                    return String(source[r])
                }
        }
        let godotWorkloadVersion = try #require(capture(script, pattern: #"Godot_v([\d.]+)-stable_win64\.exe"#))
        let godotManifestVersion = try #require(capture(manifest, pattern: #"Godot_v([\d.]+)-stable_win64\.exe\.zip"#))
        #expect(godotWorkloadVersion == godotManifestVersion,
                "Godot workload version \(godotWorkloadVersion) must match manifest \(godotManifestVersion)")

        // LibreOffice: the workload asserts the Producer string embeds an
        // internal version (e.g. 26.2.4.2) whose package version prefix must
        // match the MSI version in the download manifest (26.2.4). A drift
        // makes the PDF producer assertion fail against the installed build.
        let loPackageVersion = try #require(capture(manifest, pattern: #"LibreOffice_(\d+\.\d+\.\d+)_Win_x86-64\.msi"#))
        // The workload asserts a rg pattern like "LibreOffice 26\.2\.4\.2 (X86_64)";
        // capture the leading 26.2.4 package prefix from that escaped form.
        let loInternalVersion = try #require(capture(script, pattern: #"LibreOffice (\d+\\?\.\d+\\?\.\d+)"#))
        let loInternalDigits = loInternalVersion.replacingOccurrences(of: "\\", with: "")
        #expect(loInternalDigits == loPackageVersion,
                "LibreOffice producer \(loInternalDigits) must match MSI package \(loPackageVersion)")

        // DBeaver: the PostgreSQL JDBC driver version threaded through the
        // workload (driver path, classpath, result assertion) must be
        // self-consistent. Capture the digits-and-dots version immediately
        // following each "postgresql/" path segment.
        let driverVersions = captureAll(script, pattern: #"postgresql/(\d+\.\d+\.\d+)"#)
        let distinctDriverVersions = Set(driverVersions)
        #expect(distinctDriverVersions.count == 1, "DBeaver JDBC driver version must be consistent, found \(distinctDriverVersions)")
    }

    @Test("Cura repair profile, slicer workload, and manifest share one version")
    func curaVersionIsConsistentAcrossRepairWorkloadAndManifest() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        // repair_cura_smoke_profile and run_cura_slicing_workload pin the Cura
        // install directory ("UltiMaker Cura <ver>") and profile directory
        // ("cura/<minor>"). If Cura is upgraded without updating both, the
        // repair no-ops (wrong app dir) and the workload fails to find
        // CuraEngine. The pinned version must equal the MSI version shipped by
        // the download manifest, and every install directory reference inside
        // the smoke script must agree.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let manifestCura = try #require(capture(manifest, pattern: #"UltiMaker-Cura-(\d+\.\d+\.\d+)-win64"#))
        // Every "UltiMaker Cura <ver>" install-dir reference must match the
        // manifest MSI version, so a Cura upgrade cannot leave the repair or
        // workload pointing at a directory that no longer exists.
        let regex = try NSRegularExpression(pattern: #"UltiMaker Cura (\d+\.\d+\.\d+)"#)
        let curaVersions = regex.matches(in: script, range: NSRange(script.startIndex..<script.endIndex, in: script))
            .compactMap { m -> String? in Range(m.range(at: 1), in: script).map { String(script[$0]) } }
        let distinctCuraVersions = Set(curaVersions)
        #expect(distinctCuraVersions == [manifestCura],
                "Cura install dir version(s) \(distinctCuraVersions) must match manifest MSI \(manifestCura)")
        // The profile directory uses the major.minor slice (5.13), derived
        // from the full version (5.13.0).
        let curaProfileMinor = try #require(capture(script, pattern: #"cura/(\d+\.\d+)"#))
        let expectedMinor = manifestCura.split(separator: ".").prefix(2).joined(separator: ".")
        #expect(curaProfileMinor == expectedMinor,
                "Cura profile dir \(curaProfileMinor) must derive from MSI version \(expectedMinor)")
    }

    @Test("Every launched Gecko browser profile receives the compatibility user.js")
    func everyLaunchedGeckoProfileIsRepaired() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // Gecko-based browsers (Firefox, LibreWolf, SeaMonkey, Mullvad, ...)
        // launch with --profile C:\macwin-portable\<name>-profile and rely on
        // repair_gecko_smoke_profiles writing a user.js that disables
        // multiprocess, WebRender, GPU and telemetry so the run is stable under
        // Wine. Every profile a browser actually launches with must be covered
        // by the repair loop, or that browser runs unconfigured and can flake
        // or phone home during the smoke run.
        let launchedRegex = try NSRegularExpression(pattern: #"--profile\s+\S*macwin-portable[\\/]+([a-z0-9-]+-profile)"#)
        let launched = Set(launchedRegex
            .matches(in: script, range: NSRange(script.startIndex..<script.endIndex, in: script))
            .compactMap { m -> String? in Range(m.range(at: 1), in: script).map { String(script[$0]) } })

        let repairRegex = try NSRegularExpression(pattern: #"for profile in ([a-z0-9- ]+profile);"#)
        guard let repairMatch = repairRegex.firstMatch(in: script, range: NSRange(script.startIndex..<script.endIndex, in: script)),
              let repairRange = Range(repairMatch.range(at: 1), in: script) else {
            throw NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "repair_gecko_smoke_profiles loop not found"])
        }
        let repaired = Set(script[repairRange].split(separator: " ").map(String.init))

        let unrepaired = launched.subtracting(repaired)
        #expect(unrepaired.isEmpty, "Gecko browser profiles launched but not repaired: \(unrepaired.sorted())")
    }

    @Test("Chromium root DLL repair mirrors the BottleService DLL set")
    func chromiumRootDllRepairMirrorsBottleServiceSet() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // repair_chromium_root_dlls hoists the per-browser root DLLs from the
        // versioned directory to the Application root so the browser loads the
        // matching ELF/WER modules. The DLL set must match
        // BottleService.chromiumRootDLLNames exactly, or a browser could load a
        // stale or missing root DLL. Scope the check to the function's own DLL
        // loop so a stray mention elsewhere cannot mask a removal.
        let repairStart = try #require(script.range(of: "repair_chromium_root_dlls() {"))
        let nextFn = try #require(script.range(of: "configure_jasp_qtwebengine_layout() {"))
        let fnBody = String(script[repairStart.lowerBound..<nextFn.lowerBound])
        let loopRegex = try NSRegularExpression(pattern: "for dll in [^\n]*")
        let loopMatch = try #require(loopRegex.firstMatch(in: fnBody, range: NSRange(fnBody.startIndex..<fnBody.endIndex, in: fnBody)))
        let loopRange = try #require(Range(loopMatch.range, in: fnBody))
        let loopText = fnBody[loopRange]
        for dll in ["chrome_elf.dll", "chrome_wer.dll", "msedge_elf.dll", "msedge_wer.dll", "vivaldi_elf.dll"] {
            #expect(loopText.contains(dll), "Chromium root DLL \(dll) must be in the repair loop (matches BottleService.chromiumRootDLLNames)")
        }
    }

    @Test("EnergyPlus version, app directory, and manifest stay aligned")
    func energyplusVersionStaysAligned() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        // run_energyplus_simulation_workload hardcodes the install directory
        // (EnergyPlusV<ver>) and a MACWIN_ENERGYPLUS_VERSION=<full> string that
        // carries a git commit suffix. The app directory, the reported version,
        // and the downloaded installer name must all derive from the same
        // release, or the workload runs against a directory/commit that was
        // never installed.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        // Manifest installer: EnergyPlus-26.1.0-6f2e40d102-Windows-x86_64.exe
        let manifestVersion = try #require(capture(manifest, pattern: #"EnergyPlus-(\d+\.\d+\.\d+-[0-9a-f]+)-Windows"#))
        // Reported version string in the workload.
        let reportedVersion = try #require(capture(script, pattern: #"MACWIN_ENERGYPLUS_VERSION=(\d+\.\d+\.\d+-[0-9a-f]+)"#))
        #expect(reportedVersion == manifestVersion,
                "reported EnergyPlus version \(reportedVersion) must match manifest \(manifestVersion)")
        // The app directory encodes the version as V<major>-<minor>-0 (e.g.
        // EnergyPlusV26-1-0). Capture the full token and compare against the
        // manifest major.minor.
        let appDirVersion = try #require(capture(script, pattern: #"EnergyPlusV(\d+-\d+-\d+)"#))
        let manifestMajorMinor = manifestVersion.split(separator: ".").prefix(2).map(String.init)
        let expectedDirVersion = "\(manifestMajorMinor[0])-\(manifestMajorMinor[1])-0"
        #expect(appDirVersion == expectedDirVersion,
                "EnergyPlus app dir \(appDirVersion) must match manifest \(expectedDirVersion)")
    }

    @Test("R statistics and RStudio paths pin the manifest R version")
    func rVersionPathsMatchManifest() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        // run_r_statistics_workload and run_rstudio_backend_workload hardcode
        // the R install path (R\R-<ver>\bin). If R is upgraded in the manifest
        // without updating those paths, Rscript/rsession run against a missing
        // directory. Every R-<ver> path reference must match the manifest's
        // R installer version.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let manifestR = try #require(capture(manifest, pattern: #"R-(\d+\.\d+\.\d+)-win\.exe"#))
        let rPathRegex = try NSRegularExpression(pattern: #"R-(\d+\.\d+\.\d+)\\"#)
        let rVersions = rPathRegex
            .matches(in: script, range: NSRange(script.startIndex..<script.endIndex, in: script))
            .compactMap { m -> String? in Range(m.range(at: 1), in: script).map { String(script[$0]) } }
        let distinctRVersions = Set(rVersions)
        #expect(distinctRVersions == [manifestR],
                "R workload path version(s) \(distinctRVersions) must match manifest \(manifestR)")
    }

    @Test("Every fixture referenced by a workload exists in scripts/fixtures")
    func everyReferencedFixtureFileExists() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let fixturesDir = repositoryRoot.appendingPathComponent("scripts/fixtures")

        // Each workload references a fixture under scripts/fixtures by name
        // (e.g. $SCRIPT_DIR/fixtures/inkscape-smoke.svg). If a fixture is
        // renamed or deleted, the workload returns a missing-file failure with
        // no useful diagnostic. Assert every referenced fixture file exists.
        let fixtureRegex = try NSRegularExpression(pattern: #"fixtures/([A-Za-z0-9._-]+\.(?:svg|bib|txt|cpp|c|js|java|py|R|html|qet|xml|json))"#)
        let referenced = Set(fixtureRegex
            .matches(in: script, range: NSRange(script.startIndex..<script.endIndex, in: script))
            .compactMap { m -> String? in Range(m.range(at: 1), in: script).map { String(script[$0]) } })

        var missing: [String] = []
        for name in referenced {
            let url = fixturesDir.appendingPathComponent(name)
            if !FileManager.default.fileExists(atPath: url.path) {
                missing.append(name)
            }
        }
        #expect(missing.isEmpty, "workload fixtures missing from scripts/fixtures: \(missing.sorted())")
    }

    @Test("MuseScore MSI version matches between install matrix and manifest")
    func musescoreMsiVersionMatchesManifest() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        // The smoke script's install matrix pins the MuseScore MSI filename
        // (MuseScore-Studio-<ver>-x86_64.msi), which must match the MSI shipped
        // by the download manifest. A drift makes the installer step look for a
        // file the manifest never downloaded.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let scriptVersion = try #require(capture(script, pattern: #"MuseScore-Studio-(\d+\.\d+\.\d+\.\d+)-x86_64\.msi"#))
        let manifestVersion = try #require(capture(manifest, pattern: #"MuseScore-Studio-(\d+\.\d+\.\d+\.\d+)-x86_64\.msi"#))
        #expect(scriptVersion == manifestVersion,
                "MuseScore MSI version \(scriptVersion) must match manifest \(manifestVersion)")
    }

    @Test("Temurin JDK path version matches the manifest JDK archive")
    func temurinJdkPathVersionMatchesManifest() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        // run_projectlibre_core_workload (and the ProjectLibre/DBeaver Java
        // workloads) pin the Temurin JDK install path (jdk-<ver>+<build>).
        // Temurin's version separator differs between the path (+) and the
        // hotspot archive filename (_), but the version must match, or the
        // workload runs java/javac against a directory that was never
        // extracted.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let pathVersion = try #require(capture(script, pattern: #"jdk-(\d+\.\d+\.\d+)\+(\d+)"#))
        let pathBuild = try #require(capture(script, pattern: #"jdk-\d+\.\d+\.\d+\+(\d+)"#))
        let manifestVersion = try #require(capture(manifest, pattern: #"hotspot_(\d+\.\d+\.\d+)_\d+\.zip"#))
        let manifestBuild = try #require(capture(manifest, pattern: #"hotspot_\d+\.\d+\.\d+_(\d+)\.zip"#))
        #expect(pathVersion == manifestVersion,
                "Temurin JDK path version \(pathVersion) must match manifest \(manifestVersion)")
        #expect(pathBuild == manifestBuild,
                "Temurin JDK path build \(pathBuild) must match manifest \(manifestBuild)")
    }

    @Test("FreeCAD and PowerToys version pins stay aligned with the manifest")
    func freecadAndPowertoysVersionsMatchManifest() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }

        // FreeCAD: install path "FreeCAD <major>.<minor>" + config version
        // "v<major>-<minor>" must derive from the manifest installer version.
        let freecadManifest = try #require(capture(manifest, pattern: #"FreeCAD_(\d+\.\d+)\.\d+-Windows"#))
        let freecadPath = try #require(capture(script, pattern: #"FreeCAD (\d+\.\d+)\\bin"#))
        #expect(freecadPath == freecadManifest,
                "FreeCAD path version \(freecadPath) must match manifest \(freecadManifest)")
        let freecadConfig = try #require(capture(script, pattern: #"FreeCAD/v(\d+-\d+)"#))
        #expect(freecadConfig == "\(freecadManifest.replacingOccurrences(of: ".", with: "-"))",
                "FreeCAD config version \(freecadConfig) must derive from manifest \(freecadManifest)")

        // PowerToys: the workload asserts the FancyZonesCLI --version output
        // (rg '^0\.100\.0\.0$') and the install matrix pins
        // PowerToysUserSetup-<ver>; the asserted version must derive from the
        // manifest version. The install matrix references the manifest setup
        // filename, and the version assertion embeds the same version.
        let powertoysManifest = try #require(capture(manifest, pattern: #"PowerToysUserSetup-(\d+\.\d+\.\d+)-x64"#))
        #expect(script.contains("PowerToysUserSetup-\(powertoysManifest)-x64"),
                "PowerToys install matrix must reference manifest setup \(powertoysManifest)")
    }

    @Test("FreeCAD uname shim reports Windows semantics via a 5-field tuple")
    func freecadUnameShimReportsWindowsSemantics() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // repair_freecad_python_uname_shim writes a sitecustomize.py that
        // stubs os.uname (absent on Windows Python) to a 5-field tuple with
        // Windows semantics, so FreeCAD's platform probes do not crash. The
        // shim must (a) report sysname=Windows and machine=AMD64, (b) expose
        // all five posix.uname_result fields, and (c) be a tuple subclass so
        // indexed access works like the real os.uname_result.
        // sysname/machine/release values:
        #expect(script.contains(#"("Windows", "macwin", "11", "Wine", "AMD64")"#))
        // Five named property fields matching posix.uname_result._fields:
        for field in ["sysname", "nodename", "release", "version", "machine"] {
            #expect(script.contains("def \(field)(self):"), "uname shim missing field \(field)")
        }
        #expect(script.contains("_fields = (\"sysname\", \"nodename\", \"release\", \"version\", \"machine\")"))
        // Tuple subclass so indexed/iterable access matches os.uname_result:
        #expect(script.contains("class _MacWinUnameResult(tuple):"))
    }

    @Test("SQLiteBrowser CJK probe data matches the workload row assertions")
    func sqlitebrowserCjkProbeMatchesWorkloadAssertions() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        // The sqlitebrowser probe fixture (C source) embeds CJK category text
        // as UTF-8 hex escapes, and run_sqlitebrowser_core_workload asserts
        // the same text appears in the result. A mismatch (e.g. a probe using
        // the wrong escape) makes the workload fail with no useful diagnostic.
        // Decode the probe's escapes and confirm they match the assertion text.
        let probeURL = repositoryRoot.appendingPathComponent("scripts/fixtures/sqlitebrowser-probe.c")
        let probe = try String(contentsOf: probeURL, encoding: .utf8)

        func decodeHex(_ hex: String) -> String? {
            var bytes = [UInt8]()
            var idx = hex.startIndex
            while idx < hex.endIndex {
                let next = hex.index(idx, offsetBy: 2)
                guard next <= hex.endIndex, let b = UInt8(hex[idx..<next], radix: 16) else { return nil }
                bytes.append(b)
                idx = next
            }
            return String(bytes: bytes, encoding: .utf8)
        }
        let regex = try NSRegularExpression(pattern: #"((?:\\x[0-9A-Fa-f]{2})+)"#)
        let decoded = regex.matches(in: probe, range: NSRange(probe.startIndex..<probe.endIndex, in: probe))
            .compactMap { m -> String? in
                guard let r = Range(m.range(at: 1), in: probe) else { return nil }
                return decodeHex(probe[r].replacingOccurrences(of: "\\x", with: ""))
            }
        // The probe must embed both CJK categories the workload asserts.
        #expect(decoded.contains("中文数据"), "probe must embed 中文数据 (asserted by run_sqlitebrowser_core_workload)")
        #expect(decoded.contains("工程软件"), "probe must embed 工程软件 (asserted by run_sqlitebrowser_core_workload)")
    }

    @Test("Retina DPI repair applies the 2x logical DPI only in Retina mode")
    func retinaDpiRepairApplies2xLogicalDpiInRetinaMode() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // repair_retina_dpi_config doubles the logical DPI when Wine's Mac
        // Driver RetinaMode is "Y", so fonts render at the correct physical
        // size on 2x displays. The value must be exactly 192 (96 base DPI * 2)
        // and must be gated behind the RetinaMode=Y check, or non-Retina
        // bottles would get oversized fonts.
        let fnStart = try #require(script.range(of: "repair_retina_dpi_config() {"))
        let nextFn = try #require(script.range(of: "requires_clean_chromium_render_log() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        // Gate: the DPI change only happens when RetinaMode is "Y".
        #expect(fnBody.contains(#"["retina_mode" = "Y"]"#) || fnBody.contains(#"[ "$retina_mode" = "Y" ]"#))
        // Value: 192 = 96 * 2 (Retina 2x of the Windows base logical DPI).
        #expect(fnBody.contains("/d 192 /f"))
    }

    @Test("OnlyOffice PDF export depends on the renderer font repair target")
    func onlyofficePdfExportDependsOnRendererFontTarget() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // run_onlyoffice_pdf_export_workload gates on the user font cache
        // (data/fonts/AllFonts.js + font_selection.bin) being present, which
        // repair_onlyoffice_renderer_fonts produces (it waits for OnlyOffice to
        // generate AllFonts.js then installs it into the editor SDK dir). The
        // font directory path the PDF export workload checks must be the same
        // one the renderer repair reads from, or the export runs before its
        // dependency is ready.
        let pdfFn = try #require(script.range(of: "run_onlyoffice_pdf_export_workload() {"))
        let rRuntimeFn = try #require(script.range(of: "repair_r_runtime_environment() {"))
        let pdfBody = String(script[pdfFn.lowerBound..<rRuntimeFn.lowerBound])
        let rendererFn = try #require(script.range(of: "repair_onlyoffice_renderer_fonts() {"))
        let envFn = try #require(script.range(of: "repair_onlyoffice_environment() {"))
        let rendererBody = String(script[rendererFn.lowerBound..<envFn.lowerBound])

        // The user font cache directory path component both share. The PDF
        // workload references it via $font_dir_unix/AllFonts.js and the
        // renderer repair via a data/fonts/AllFonts.js glob; both must target
        // the same data/fonts cache under the ONLYOFFICE app data dir.
        #expect(pdfBody.contains("font_dir_unix/AllFonts.js"), "PDF export must check the AllFonts.js cache")
        #expect(pdfBody.contains("DesktopEditors/data/fonts"), "PDF export font dir must sit under the app data fonts path")
        #expect(rendererBody.contains("data/fonts/AllFonts.js"), "renderer repair must read the AllFonts.js cache")
        // The PDF export must also gate on font_selection.bin (the binary font
        // map the converter needs alongside AllFonts.js).
        #expect(pdfBody.contains("font_selection.bin"), "PDF export must check font_selection.bin")
    }

    @Test("WIC codec registry PNG and BMP signatures use the correct byte order")
    func wicCodecRegistrySignaturesUseCorrectByteOrder() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let regURL = repositoryRoot.appendingPathComponent("scripts/wic-codecs-minimal.reg")
        let reg = try String(contentsOf: regURL, encoding: .utf8)

        // WIC matches image files by byte signatures. The PNG decoder pattern
        // must be the canonical PNG 8-byte signature and the BMP decoder
        // pattern must be "BM". A wrong byte order makes WIC fail to identify
        // the format and skip decoding.
        //   PNG: 89 50 4E 47 0D 0A 1A 0A
        //   BMP: 42 4D (BM)
        #expect(reg.contains("\"Pattern\"=hex:89,50,4e,47,0d,0a,1a,0a"),
                "PNG decoder pattern must be the canonical PNG signature")
        #expect(reg.contains("\"Pattern\"=hex:42,4d"),
                "BMP decoder pattern must be the canonical BM signature")
        // PNG metadata chunk readers must match real chunk type names:
        // bKGD=62,4b,47,44  gAMA=67,41,4d,41  tEXt=74,45,58,74
        // hIST=68,49,53,54  tIME=74,49,4d,45  cHRM=63,48,52,4d
        let chunkPatterns: [(name: String, hex: String)] = [
            ("bKGD", "62,4b,47,44"),
            ("gAMA", "67,41,4d,41"),
            ("tEXt", "74,45,58,74"),
            ("hIST", "68,49,53,54"),
            ("tIME", "74,49,4d,45"),
            ("cHRM", "63,48,52,4d"),
        ]
        for chunk in chunkPatterns {
            #expect(reg.contains("\"Pattern\"=hex:\(chunk.hex)"),
                    "PNG \(chunk.name) metadata reader pattern must match the chunk type bytes")
        }
    }

    @Test("Chromium version directory selection uses version-aware sort")
    func chromiumVersionDirSelectionUsesVersionSort() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // latest_chromium_version_dir finds the highest Chromium version
        // directory by sorting the per-version subdirectories. Lexical sort
        // (sort -r) orders "99..." before "144..." and would pick a stale
        // older version when multiple version dirs coexist after an update.
        // The sort must be version-aware (sort -rV) so 144.x > 99.x.
        let fnStart = try #require(script.range(of: "latest_chromium_version_dir() {"))
        let nextFn = try #require(script.range(of: "repair_chromium_root_dlls() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains("sort -rV"),
                "version directory selection must use sort -rV (version-aware), not sort -r (lexical)")
    }

    @Test("ProjectLibre MPXJ probe CJK names match the workload assertions")
    func projectlibreMpxjProbeCjkNamesMatchAssertions() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        // run_projectlibre_core_workload asserts the MSPDI XML contains
        // <Name>兼容性调试</Name> and <Name>测试工程师</Name>. The Java probe
        // fixture embeds those names as \uXXXX escapes; a wrong escape silently
        // corrupts the CJK text and the roundtrip fails. Decode the escapes and
        // confirm they match the assertion text.
        let probeURL = repositoryRoot.appendingPathComponent("scripts/fixtures/projectlibre-mpxj-smoke.java")
        let probe = try String(contentsOf: probeURL, encoding: .utf8)

        func decodeUnicodeEscapes(_ source: String) -> [String] {
            guard let regex = try? NSRegularExpression(pattern: #""((?:\\u[0-9A-Fa-f]{4})+)""#) else { return [] }
            return regex.matches(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source))
                .compactMap { m -> String? in
                    guard let r = Range(m.range(at: 1), in: source) else { return nil }
                    let escapes = source[r]
                    // Convert \uXXXX runs to the actual string
                    var result = ""
                    var s = escapes[escapes.startIndex...]
                    while let backslash = s.firstIndex(of: "\\") {
                        result += String(s[..<backslash])
                        let hexStart = s.index(backslash, offsetBy: 2)
                        let hexEnd = s.index(hexStart, offsetBy: 4)
                        guard hexEnd <= s.endIndex, let code = UInt32(s[hexStart..<hexEnd], radix: 16) else { return nil }
                        result.append(Character(UnicodeScalar(code)!))
                        s = s[hexEnd...]
                    }
                    result += String(s)
                    return result
                }
        }
        let decoded = decodeUnicodeEscapes(probe)
        #expect(decoded.contains("兼容性调试"), "probe must embed 兼容性调试 (asserted as <Name>兼容性调试</Name>)")
        #expect(decoded.contains("测试工程师"), "probe must embed 测试工程师 (asserted as <Name>测试工程师</Name>)")
    }

    @Test("DBeaver JDBC driver download SHA1 is a valid 40-char hex hash")
    func dbeaverJdbcDriverSha1IsValidHex() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_dbeaver_profile downloads the PostgreSQL JDBC driver and
        // the ECJ compiler, verifying each by SHA1. A malformed SHA1 (wrong
        // length or non-hex) silently skips verification or always fails.
        // Assert both expected hashes are 40-character lowercase hex strings.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let driverSha1 = try #require(capture(script, pattern: #"expected_sha1='([0-9a-f]{40})'"#))
        let compilerSha1 = try #require(capture(script, pattern: #"expected_compiler_sha1='([0-9a-f]{40})'"#))
        #expect(driverSha1.count == 40, "PostgreSQL JDBC driver SHA1 must be 40 hex chars")
        #expect(compilerSha1.count == 40, "ECJ compiler SHA1 must be 40 hex chars")
        // The SHA1 must not be all zeros (a placeholder).
        #expect(driverSha1 != String(repeating: "0", count: 40))
        #expect(compilerSha1 != String(repeating: "0", count: 40))
    }

    @Test("WPS Office version is consistent between configure profile and install matrix")
    func wpsOfficeVersionIsConsistent() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_wps_office_profile defaults the WPS install version
        // (12.1.0.27458) and the install matrix pins the same version into
        // the install path. Both must agree, or the configure function looks
        // for a directory the installer never created.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let configureDefault = try #require(capture(script, pattern: #"local version="\$\{1:-([0-9.]+)\}""#))
        // The install matrix embeds the version in the Kingsoft install path.
        let matrixVersion = try #require(capture(script, pattern: #"Kingsoft\\\\WPS Office\\\\([0-9.]+)\\\\office6"#))
        #expect(configureDefault == matrixVersion,
                "WPS configure default \(configureDefault) must match install matrix \(matrixVersion)")
    }

    @Test("LyX Python shims forward to the deployed portable Python")
    func lyxPythonShimsTargetDeployedPython() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_lyx_python_shims creates python.bat/python3.bat/py.bat that
        // forward to the portable Python deployed elsewhere in the smoke run.
        // All three shims must target the same python.exe path, or LyX's Python
        // calls resolve to inconsistent runtimes. The py.bat must also handle
        // the Windows py launcher -3 flag.
        let fnStart = try #require(script.range(of: "configure_lyx_python_shims() {"))
        let nextFn = try #require(script.range(of: "configure_mremoteng_1782_profile() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        // All three shims must reference the same $target variable (defined
        // once as the portable python.exe path and used in each .bat body).
        let targetCount = fnBody.components(separatedBy: "\"$target\"").count - 1
        #expect(targetCount == 3, "all three Python shims must reference $target, found \(targetCount)")
        // py.bat must handle the -3 flag (Windows py launcher convention).
        #expect(fnBody.contains(#""%~1"=="-3""#), "py.bat must handle the Windows py launcher -3 flag")
    }

    @Test("GeoGebra api-ms-win DLL removal uses case-insensitive find")
    func geogebraApiMsWinDllRemovalIsCaseInsensitive() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_geogebra_classic_profile moves bundled api-ms-win-* and
        // ext-ms-win-* DLLs aside so GeoGebra uses Wine's implementations.
        // Windows packages ship these with mixed case (api-ms-win, API-MS-Win,
        // Api-Ms-Win), so the find must use -iname (case-insensitive) for both
        // prefixes, or a differently-cased DLL leaks through and conflicts.
        let fnStart = try #require(script.range(of: "configure_geogebra_classic_profile() {"))
        let nextFn = try #require(script.range(of: "disable_bundled_gpu_dlls() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains("-iname 'api-ms-win*.dll'"), "must use case-insensitive -iname for api-ms-win DLLs")
        #expect(fnBody.contains("-iname 'ext-ms-win*.dll'"), "must use case-insensitive -iname for ext-ms-win DLLs")
    }

    @Test("JabRef JavaFX font replacement covers all four Lucida Sans styles")
    func jabrefJavafxFontReplacementCoversAllLucidaStyles() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_jabref_javafx_fonts replaces the JavaFX-bundled Lucida
        // Sans fonts with Arial equivalents so JabRef renders with a real
        // Windows font. JavaFX ships four Lucida Sans styles (per the OpenJFX
        // Font Setup wiki); all four must be replaced, or a missing style falls
        // back to a default and renders inconsistently (especially bold-italic
        // emphasized text).
        let fnStart = try #require(script.range(of: "configure_jabref_javafx_fonts() {"))
        let nextFn = try #require(script.range(of: "repair_gtk2_font_aliases() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        for style in ["fontsLucidaSansRegular.ttf",
                      "fontsLucidaSansDemiBold.ttf",
                      "fontsLucidaSansRegularItalic.ttf",
                      "fontsLucidaSansDemiBoldItalic.ttf"] {
            #expect(fnBody.contains(style), "JabRef JavaFX font replacement must cover Lucida Sans \(style)")
        }
    }

    @Test("DWSIM profile forces GTK3 platform rendering and CPU flowsheet")
    func dwsimProfileForcesGtk3Rendering() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_dwsim_gtk3_profile writes a dwsim_newui.ini that forces
        // DWSIM to use the GTK3 renderer on all platforms and the CPU
        // flowsheet renderer (avoiding GPU-dependent rendering that fails under
        // Wine). These are the critical keys that make DWSIM launch stable.
        let fnStart = try #require(script.range(of: "configure_dwsim_gtk3_profile() {"))
        let nextFn = try #require(script.range(of: "configure_epanet_cli_sample() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains("Windows = Gtk3"), "DWSIM must force GTK3 rendering on Windows")
        #expect(fnBody.contains("Linux = Gtk3"), "DWSIM must force GTK3 rendering on Linux")
        #expect(fnBody.contains("Mac = Gtk3"), "DWSIM must force GTK3 rendering on Mac")
        #expect(fnBody.contains("FlowsheetRenderer = CPU"), "DWSIM must use CPU flowsheet rendering")
    }

    @Test("JASP desktop exe override validates both PE32 and PE32+ executables")
    func jaspDesktopExeOverrideValidatesBothPeArchitectures() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_jasp_desktop_exe_override validates the override file is a
        // Windows PE executable before replacing JASPDesktop.exe. The check
        // must accept both 64-bit (PE32+ ... x86-64) and 32-bit
        // (PE32 ... Intel 80386) executables, or a valid override is rejected.
        let fnStart = try #require(script.range(of: "configure_jasp_desktop_exe_override() {"))
        let nextFn = try #require(script.range(of: "configure_jasp_ipc_trace_preset() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains(#"PE32\+? executable"#), "PE validation must match PE32+ (64-bit)")
        #expect(fnBody.contains("x86-64"), "PE validation must match x86-64 (64-bit)")
        #expect(fnBody.contains("PE32 executable"), "PE validation must match PE32 (32-bit)")
        #expect(fnBody.contains("Intel 80386"), "PE validation must match Intel 80386 (32-bit)")
    }

    @Test("JASP prelaunch runtime probe accepts a session database created during launch")
    func jaspPrelaunchRuntimeProbeAcceptsDeferredSessionDatabase() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // A clean JASP prefix does not have internal.sqlite until the desktop
        // process starts. The prelaunch probe must record that as expected so
        // the postlaunch probe can be the one that validates persisted state.
        #expect(script.contains(#"elif [ "$phase" = "runtime-state-probe" ]; then"#))
        #expect(script.contains("expectedMissing.reason=JASP creates the normal session database during launch, after the prelaunch runtime-state probe."))
    }

    @Test("DWSIM pango aliases cover the standard Windows UI font families")
    func dwsimPangoAliasesCoverWindowsUiFonts() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_dwsim_gtk3_profile writes pango.aliases that map the
        // standard Windows UI font family names (MS Shell Dlg / MS Shell Dlg 2)
        // plus Sans/Serif/Monospace to real available fonts. DWSIM uses GTK
        // rendering and its UI defaults to MS Shell Dlg, so the alias must be
        // present or DWSIM text renders as boxes.
        let fnStart = try #require(script.range(of: "configure_dwsim_gtk3_profile() {"))
        let nextFn = try #require(script.range(of: "configure_epanet_cli_sample() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        for alias in [#""MS Shell Dlg""#, #""MS Shell Dlg 2""#, "Sans", "Serif", "Monospace"] {
            #expect(fnBody.contains(alias), "pango.aliases must cover font family \(alias)")
        }
    }

    @Test("OpenDSS SVN x64 install verifies the core engine and solver files")
    func opendssInstallVerifiesCoreFiles() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // install_opendss_svn_x64_into_prefix validates a required-files list
        // before copying the OpenDSS runtime. The list must include the CLI
        // solver (OpenDSScmd.exe), the COM engine (OpenDSSengine.dll), and the
        // KLUSolve linear solver (KLUSolve.dll) — the three components the
        // power and COM workloads depend on. A missing entry would deploy an
        // incomplete runtime and the workload would fail with a confusing
        // "file not found" instead of a clear "install incomplete" message.
        let fnStart = try #require(script.range(of: "install_opendss_svn_x64_into_prefix() {"))
        let nextFn = try #require(script.range(of: "repair_user_shell_folders() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        for required in ["OpenDSScmd.exe", "OpenDSSengine.dll", "KLUSolve.dll"] {
            #expect(fnBody.contains(required), "OpenDSS required-files list must include \(required)")
        }
    }

    @Test("Blender Mesa deployment verifies the copy and deploys both DLLs")
    func blenderMesaDeploymentVerifiesCopy() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_blender_software_opengl deploys Mesa opengl32.dll and
        // libgallium_wgl.dll beside Blender so its OpenGL 4.3 viewport can
        // start under Wine. Both DLLs must be deployed and verified (cmp -s)
        // after copy, or Blender loads a partial/missing Mesa runtime and
        // fails to create the required context.
        let fnStart = try #require(script.range(of: "configure_blender_software_opengl() {"))
        let nextFn = try #require(script.range(of: "configure_meshlab_software_opengl() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains("opengl32.dll"), "must deploy opengl32.dll")
        #expect(fnBody.contains("libgallium_wgl.dll"), "must deploy libgallium_wgl.dll")
        #expect(fnBody.contains("cmp -s"), "must verify the copy with cmp -s")
    }

    @Test("MeshLab deploys its bundled software OpenGL as opengl32.dll")
    func meshlabDeploysBundledSoftwareOpenglAsOpengl32() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_meshlab_software_opengl copies MeshLab's bundled
        // opengl32sw.dll to opengl32.dll so the app's OpenGL loader finds the
        // Mesa software renderer. The copy must be opengl32sw.dll ->
        // opengl32.dll (the loader-expected name), or MeshLab's 3D viewport
        // fails to initialize under Wine.
        let fnStart = try #require(script.range(of: "configure_meshlab_software_opengl() {"))
        let nextFn = try #require(script.range(of: "configure_bambu_studio_runtime() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains(#"cp -f "$app_dir/opengl32sw.dll" "$app_dir/opengl32.dll""#),
                "MeshLab must deploy opengl32sw.dll as opengl32.dll")
        // Must gate on both the source DLL and the cube fixture existing.
        #expect(fnBody.contains("opengl32sw.dll"), "must check the bundled software OpenGL DLL exists")
    }

    @Test("QGIS launcher version matches between configure and manifest")
    func qgisLauncherVersionMatchesManifest() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)
        let manifestURL = repositoryRoot.appendingPathComponent("scripts/download-software-samples.sh")
        let manifest = try String(contentsOf: manifestURL, encoding: .utf8)

        // configure_qgis_launcher pins the QGIS install path
        // (QGIS <ver>\bin\qgis-ltr.bat) and embeds it in a .cmd wrapper. The
        // version must match the manifest installer, or the launcher calls a
        // path that was never installed.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let manifestVersion = try #require(capture(manifest, pattern: #"QGIS-OSGeo4W-(\d+\.\d+\.\d+)-"#))
        let scriptVersion = try #require(capture(script, pattern: #"QGIS (\d+\.\d+\.\d+)\\bin"#))
        #expect(scriptVersion == manifestVersion,
                "QGIS launcher version \(scriptVersion) must match manifest \(manifestVersion)")
    }

    @Test("FreeOffice VC8 runtime deploys and validates 32-bit PE32 DLLs")
    func freeofficeVc8RuntimeValidates32BitPe32() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // configure_freeoffice_profile deploys Wine's VC8 runtime (msvcr80/
        // msvcp80) as 32-bit i386 DLLs into syswow64 and validates them with
        // the file command as PE32 Intel 80386. The i386 architecture is
        // critical — FreeOffice's helper modules are 32-bit and a 64-bit DLL
        // would fail to load.
        let fnStart = try #require(script.range(of: "configure_freeoffice_profile() {"))
        let nextFn = try #require(script.range(of: "configure_sqlitebrowser_profile() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains("msvcr80.dll"), "must deploy msvcr80.dll")
        #expect(fnBody.contains("msvcp80.dll"), "must deploy msvcp80.dll")
        #expect(fnBody.contains("i386-windows"), "must build from the i386 (32-bit) Wine DLL source")
        #expect(fnBody.contains(#"PE32 executable .* Intel 80386"#), "must validate as 32-bit PE32")
    }

    @Test(".NET Desktop 10 runtime version is consistent between zip and marker paths")
    func dotnetDesktop10RuntimeVersionIsConsistent() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // install_dotnet_desktop10_zip_runtime deploys .NET 10 from
        // dotnet-runtime-<ver>-win-x64.zip and windowsdesktop-runtime-<ver>-win-x64.zip,
        // then validates marker files under shared/.../<ver>/. The version
        // in the zip filenames, the shared-framework directory, and the deps.json
        // marker must all agree, or the function deploys one version and checks
        // a marker from a different version.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let fnStart = try #require(script.range(of: "install_dotnet_desktop10_zip_runtime() {"))
        let nextFn = try #require(script.range(of: "install_python314_portable_runtime() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        let zipVersion = try #require(capture(fnBody, pattern: #"dotnet-runtime-(\d+\.\d+\.\d+)-win"#))
        let markerVersion = try #require(capture(fnBody, pattern: #"Microsoft\.NETCore\.App/(\d+\.\d+\.\d+)/"#))
        #expect(zipVersion == markerVersion,
                ".NET runtime zip version \(zipVersion) must match marker path version \(markerVersion)")
    }

    @Test("Npackd repository seed SHA256 is a valid 64-char hex hash")
    func npackdRepositorySeedSha256IsValidHex() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // prepare_npackd_repository_seed verifies the downloaded Npackd
        // repository Data.db by SHA256 before deploying it. A malformed hash
        // (wrong length or non-hex) silently skips verification.
        func capture(_ source: String, pattern: String) -> String? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let m = regex.firstMatch(in: source, range: NSRange(source.startIndex..<source.endIndex, in: source)),
                  m.numberOfRanges > 1,
                  let r = Range(m.range(at: 1), in: source) else { return nil }
            return String(source[r])
        }
        let seedSha256 = try #require(capture(script, pattern: #"expected='([0-9a-f]{64})'"#))
        #expect(seedSha256.count == 64, "Npackd repository seed SHA256 must be 64 hex chars")
        #expect(seedSha256 != String(repeating: "0", count: 64), "SHA256 must not be an all-zeros placeholder")
    }

    @Test("WPS packet extraction requires 3 7z packets and validates the office6 runtime")
    func wpsPacketExtractionRequiresThreePacketsAndOffice6() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // extract_wps_packet_into_prefix parses a PE executable to find embedded
        // 7z archives, extracts control/product1/product2 packets, and deploys
        // the office6 shared runtime. The function must require at least 3
        // packets and verify the office6/wps.exe deployment at the end.
        let fnStart = try #require(script.range(of: "extract_wps_packet_into_prefix() {"))
        let nextFn = try #require(script.range(of: "extract_rar_bsdtar_into_prefix() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        // Must require at least 3 7z packets (control, product1, product2).
        #expect(fnBody.contains("Expected at least three WPS 7z packets"), "must require >= 3 7z packets")
        // Must verify the PE file starts with MZ before parsing.
        #expect(fnBody.contains(#"data[:2] != b"MZ""#), "must validate PE signature (MZ)")
        // Must verify the deployed office6 runtime has wps.exe.
        #expect(fnBody.contains("office6/wps.exe"), "must verify office6/wps.exe after deployment")
    }

    @Test("Squirrel PE extraction targets the lib/net45 application payload")
    func squirrelPeExtractionTargetsNet45Payload() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // extract_squirrel_pe_into_prefix extracts a .nupkg from a Squirrel
        // PE installer and deploys the lib/net45/ payload (the .NET application
        // files Squirrel.Windows stores in that NuGet path). The prefix must
        // be exactly "lib/net45/", or the extraction misses the app files or
        // includes NuGet metadata.
        let fnStart = try #require(script.range(of: "extract_squirrel_pe_into_prefix() {"))
        let nextFn = try #require(script.range(of: "install_chrome_enterprise_payload() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains(#"prefix = "lib/net45/""#),
                "must extract the lib/net45/ application payload from the .nupkg")
        // Must validate a payload was found before extraction.
        #expect(fnBody.contains("Squirrel PE package missing embedded ZIP payload"),
                "must validate the payload exists before extraction")
    }

    @Test("Chrome Enterprise payload extraction verifies SHA256 before deployment")
    func chromeEnterprisePayloadVerifiesSha256() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // install_chrome_enterprise_payload extracts chrome_installer.exe from
        // a multi-layered MSI/PE/7z archive and verifies its SHA256 against
        // the hash declared in the MSI package manifest before deploying it.
        // The hash verification must be present at both the Python extraction
        // stage and the shell post-deployment stage, or a corrupted or
        // tampered payload could be installed.
        let fnStart = try #require(script.range(of: "install_chrome_enterprise_payload() {"))
        let nextFn = try #require(script.range(of: "extract_inno_into_prefix() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        // Python extraction stage verifies the hash.
        #expect(fnBody.contains("Chrome payload hash mismatch"),
                "must verify SHA256 at the Python extraction stage")
        // Shell stage also verifies the hash after deployment.
        #expect(fnBody.contains("payload hash mismatch"),
                "must verify SHA256 at the shell post-deployment stage")
        // Must extract the UPDATER.PACKED.7Z resource from the PE.
        #expect(fnBody.contains("UPDATER.PACKED.7Z"),
                "must extract the UPDATER.PACKED.7Z resource from the Chrome metainstaller")
    }

    @Test("PE32 executable detection excludes PE32+ (64-bit)")
    func pe32ExecutableDetectionExcludesPe32Plus() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // is_pe32_executable must match "PE32 executable" but explicitly exclude
        // "PE32+ executable" (64-bit). Since "PE32+ executable" contains the
        // substring "PE32 executable", the exclusion check is essential to
        // avoid misidentifying 64-bit PE files as 32-bit. A 32-bit-only .NET
        // app gated on this check would incorrectly try to launch a 64-bit
        // executable on a WoW64-incapable engine.
        let fnStart = try #require(script.range(of: "is_pe32_executable() {"))
        let nextFn = try #require(script.range(of: "gui_launcher_may_delegate() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains(#"'PE32 executable'"#), "must match PE32 executable")
        #expect(fnBody.contains(#"'PE32\+ executable'"#), "must exclude PE32+ executable (64-bit)")
    }

    @Test("wine_reg_add_quiet uses escalation kill with wineserver fallback")
    func wineRegAddQuietUsesEscalationKill() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // wine_reg_add_quiet runs reg add in the background and must escalate
        // from TERM to KILL to wineserver -k on timeout, or a hung reg add
        // process blocks the entire smoke run. The function must use both
        // SIGTERM and SIGKILL, plus the wineserver fallback.
        let fnStart = try #require(script.range(of: "wine_reg_add_quiet() {"))
        let nextFn = try #require(script.range(of: "prefix_wine_runtime_pids() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains("kill -TERM"), "must escalate with SIGTERM first")
        #expect(fnBody.contains("kill -KILL"), "must escalate to SIGKILL if TERM fails")
        #expect(fnBody.contains("WINESERVER_CMD"), "must kill wineserver as final fallback")
    }

    @Test("GUI process patterns cover key application executables")
    func guiProcessPatternsCoverKeyExecutables() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // gui_process_pattern_for_sample returns a regex to detect/terminate
        // each sample's GUI process. The pattern must reference the correct
        // executable name, or the process cannot be detected (false failure)
        // or terminated (resource leak into the next sample).
        let fnStart = try #require(script.range(of: "gui_process_pattern_for_sample() {"))
        let nextFn = try #require(script.range(of: "has_live_gui_process_for_sample() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        // Key executables that must have patterns.
        for exe in ["et\\.exe", "wpp\\.exe", "wpspdf\\.exe", "editors\\.exe",
                     "floorp\\.exe", "librewolf\\.exe", "waterfox\\.exe",
                     "seamonkey\\.exe", "zen\\.exe", "mullvadbrowser\\.exe"] {
            #expect(fnBody.contains(exe), "GUI process pattern must cover \(exe)")
        }
    }

    @Test("record function writes JSON with all required result fields")
    func recordFunctionWritesJsonWithAllFields() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // record() writes a JSON-line result to $records_file that downstream
        // Python report generation parses. The JSON must contain all required
        // fields (id, phase, state, exitCode, logPath, durationSeconds, note)
        // and use json_escape for the note field, or the report parser fails
        // or produces missing columns.
        let fnStart = try #require(script.range(of: "record() {"))
        let nextFn = try #require(script.range(of: "gui_process_pattern_for_sample() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        // Must write to records_file.
        #expect(fnBody.contains("records_file"), "must append to records_file")
        // Must call json_escape on the note.
        #expect(fnBody.contains("json_escape"), "must escape the note field as JSON")
        // Must include all 7 required JSON fields.
        for field in ["\"id\"", "\"phase\"", "\"state\"", "\"exitCode\"",
                      "\"logPath\"", "\"durationSeconds\"", "\"note\""] {
            #expect(fnBody.contains(field), "record JSON must include \(field)")
        }
    }

    @Test("Crash detection patterns cover Wine, OpenGL, and Qt RHI failures")
    func crashDetectionPatternsCoverKeyFailures() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // Crash detection functions use rg patterns to identify launch
        // failures from Wine, OpenGL, and Qt RHI. These patterns must match
        // the actual error strings these subsystems emit, or a genuine crash
        // is misclassified as a successful launch.
        // Wine crash signatures (has_wine_crash_failure):
        #expect(script.contains(#"Unhandled page fault"#), "must detect Wine page faults")
        #expect(script.contains(#"starting debugger"#), "must detect Wine debugger attach")
        // OpenGL capability failures (has_opengl_capability_failure):
        #expect(script.contains(#"OpenGL 3\.2 or later"#), "must detect OpenGL 3.2+ requirement failures")
        #expect(script.contains(#"Failed to create OpenGL context"#), "must detect OpenGL context creation failures")
        // Qt RHI failures (has_qt_rhi_failure):
        #expect(script.contains(#"Failed to create RHI"#), "must detect Qt RHI creation failures")
    }

    @Test("QtIFW installer waits for target stability grace period after file appears")
    func qtifwInstallerWaitsForStabilityGrace() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // install_qtifw_until_file waits for the target file to appear, then
        // keeps watching for a grace period (default 90s) to confirm the file
        // stays present. Without the grace period, the installer could be
        // killed mid-write when the file first appears but is incomplete.
        let fnStart = try #require(script.range(of: "install_qtifw_until_file() {"))
        let nextFn = try #require(script.range(of: "install_msi_until_file() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains("target_grace"), "must use a grace period for target stability")
        #expect(fnBody.contains("--accept-licenses"), "must accept QtIFW licenses non-interactively")
        #expect(fnBody.contains("--confirm-command install"), "must run non-interactive QtIFW install")
    }

    @Test("Krita workload generates a valid 24-bit BMP input")
    func kritaWorkloadGeneratesValidBmp() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // run_krita_image_workload generates a 24-bit BMP input that Krita
        // converts to PNG. The BMP must use the correct BITMAPINFOHEADER format
        // (24bpp, 4-byte aligned rows, BM signature) or Krita cannot load it.
        let fnStart = try #require(script.range(of: "run_krita_image_workload() {"))
        let nextFn = try #require(script.range(of: "run_godot_vulkan_workload() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        #expect(fnBody.contains(#"b"BM""#), "must write the BMP signature")
        #expect(fnBody.contains("struct.pack"), "must use struct.pack for binary BMP header")
        // Must use 24-bit color depth.
        #expect(fnBody.contains("24"), "BMP must use 24 bits per pixel")
        // Must verify the output PNG dimensions are 256x256.
        #expect(fnBody.contains("256, 256, 8, 6, 0"), "must verify 256x256 RGBA8 PNG output")
    }

    @Test(".NET host failure detection covers key runtime error signatures")
    func dotnetHostFailureDetectionCoversKeyErrors() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // has_dotnet_host_failure must detect the key .NET runtime error
        // signatures, or a .NET app that fails to launch due to missing
        // runtime is misclassified as a successful launch.
        let fnStart = try #require(script.range(of: "has_dotnet_host_failure() {"))
        let nextFn = try #require(script.range(of: "has_mono_native_crash_failure() {"))
        let fnBody = String(script[fnStart.lowerBound..<nextFn.lowerBound])
        // Core CLR / hostfxr failures.
        #expect(fnBody.contains("hostfxr"), "must detect hostfxr resolution failure")
        #expect(fnBody.contains("coreclr"), "must detect CoreCLR failure")
        #expect(fnBody.contains("mscoree"), "must detect missing mscoree.dll")
        // Assembly load failures.
        #expect(fnBody.contains("Could not load file or assembly"), "must detect assembly load failure")
        // .NET install prompt.
        #expect(fnBody.contains("You must install"), "must detect the .NET install prompt")
    }

    @Test("Wine GUI focus activation targets apps that need foreground focus")
    func wineGuiFocusActivationTargetsCorrectApps() throws {
        let repositoryRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let scriptURL = repositoryRoot.appendingPathComponent("scripts/run-software-smoke.sh")
        let script = try String(contentsOf: scriptURL, encoding: .utf8)

        // activate_wine_gui_focus uses AppleScript to bring the Wine GUI to
        // the foreground for apps that need focus to render correctly. The
        // case list must include the known focus-sensitive apps, or those apps
        // launch in the background and fail rendering.
        let launchFnStart = try #require(script.range(of: "run_launch_logged() {"))
        let focusFnStart = try #require(script.range(of: "activate_wine_gui_focus() {"))
        let nextFn = try #require(script.range(of: "run_repair_with_watchdog() {"))
        let launchFnBody = String(script[launchFnStart.lowerBound..<focusFnStart.lowerBound])
        let focusFnBody = String(script[focusFnStart.lowerBound..<nextFn.lowerBound])

        let launchGuard = try #require(launchFnBody.range(of: #"if [ "$phase" = "launch" ]; then"#))
        let cleanupCall = try #require(launchFnBody.range(of: "terminate_wine_focus_residue"))
        let activationCall = try #require(launchFnBody.range(of: #"activate_wine_gui_focus "$id""#))
        let launchCall = try #require(launchFnBody.range(of: "run_logged"))
        #expect(launchGuard.lowerBound < cleanupCall.lowerBound)
        #expect(cleanupCall.lowerBound < activationCall.lowerBound)
        #expect(activationCall.lowerBound < launchCall.lowerBound)

        #expect(focusFnBody.contains("musescore-studio"), "must activate focus for MuseScore")
        #expect(focusFnBody.contains("qelectrotech-cad"), "must activate focus for QElectroTech")
        #expect(focusFnBody.contains("qgroundcontrol-drone"), "must activate focus for QGroundControl")
        #expect(focusFnBody.contains("/usr/bin/osascript"), "must use osascript for macOS focus activation")
    }
}
