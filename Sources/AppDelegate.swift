import AppKit
import ApplicationServices
import CoreGraphics

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var timer: Timer?
    private var hold = HoldTimerState()
    private let hud = HoldHUD()
    private var enabled = true

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        startGuardIfTrusted()
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopGuard()
    }

    private func buildMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem?.button?.title = "⌘Q"

        let menu = NSMenu()
        let toggle = NSMenuItem(title: "Quit Guard Enabled",
                                action: #selector(toggleEnabled(_:)),
                                keyEquivalent: "")
        toggle.target = self
        toggle.state = .on
        menu.addItem(toggle)

        let permission = NSMenuItem(title: "Accessibility Permission Required",
                                    action: #selector(openPrivacy(_:)),
                                    keyEquivalent: "")
        permission.target = self
        permission.tag = 101
        menu.addItem(permission)

        let open = NSMenuItem(title: "Open Accessibility Settings",
                              action: #selector(openPrivacy(_:)),
                              keyEquivalent: "")
        open.target = self
        menu.addItem(open)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit QuitGuard",
                                action: #selector(NSApplication.terminate(_:)),
                                keyEquivalent: "q"))
        statusItem?.menu = menu
        updatePermissionItem()
    }

    @objc private func toggleEnabled(_ sender: NSMenuItem) {
        enabled.toggle()
        sender.state = enabled ? .on : .off
        if enabled {
            startGuardIfTrusted()
        } else {
            stopGuard()
        }
    }

    @objc private func openPrivacy(_ sender: NSMenuItem) {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        AXIsProcessTrustedWithOptions(options as CFDictionary)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private func startGuardIfTrusted() {
        updatePermissionItem()
        guard enabled else { return }
        let trusted = AXIsProcessTrusted()
        if !trusted {
            updatePermissionItem()
            return
        }
        installTap()
    }

    private func updatePermissionItem() {
        let trusted = AXIsProcessTrusted()
        statusItem?.menu?.items.first(where: { $0.tag == 101 })?.isHidden = trusted
        statusItem?.button?.title = trusted ? "⌘Q" : "⌘Q!"
    }

    private func installTap() {
        guard eventTap == nil else { return }

        let mask = (1 << CGEventType.keyDown.rawValue)
            | (1 << CGEventType.keyUp.rawValue)
            | (1 << CGEventType.flagsChanged.rawValue)

        let pointer = Unmanaged.passUnretained(self).toOpaque()
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(mask),
            callback: Self.eventCallback,
            userInfo: pointer
        ) else { return }

        eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
    }

    private func stopGuard() {
        cancelHold()
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        runLoopSource = nil
        eventTap = nil
    }

    private static let eventCallback: CGEventTapCallBack = {
        proxy, type, event, userInfo in
        guard let userInfo else { return Unmanaged.passUnretained(event) }
        let app = Unmanaged<AppDelegate>.fromOpaque(userInfo).takeUnretainedValue()
        return app.handleEvent(proxy: proxy, type: type, event: event)
    }

    private func handleEvent(proxy: CGEventTapProxy,
                             type: CGEventType,
                             event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let eventTap { CGEvent.tapEnable(tap: eventTap, enable: true) }
            return Unmanaged.passUnretained(event)
        }

        let keyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let commandHeld = event.flags.contains(.maskCommand)

        if type == .keyDown {
            if keyCode == 12 && commandHeld {
                beginHold()
                return nil
            }
            if hold.isHolding {
                cancelHold()
            }
        } else if type == .keyUp {
            if keyCode == 12 {
                cancelHold()
                return nil
            }
            if hold.isHolding && !commandHeld {
                cancelHold()
            }
        } else if type == .flagsChanged {
            if hold.isHolding && !commandHeld {
                cancelHold()
            }
        }
        return Unmanaged.passUnretained(event)
    }

    private func beginHold() {
        if hold.isHolding { return }
        hold.begin(at: ProcessInfo.processInfo.systemUptime)
        hud.update(progress: 0)
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0,
                                     repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    private func tick() {
        let now = ProcessInfo.processInfo.systemUptime
        if hold.update(at: now) {
            timer?.invalidate()
            timer = nil
            hud.hide()
            hold.cancel()
            NSApplication.shared.terminate(nil)
        } else {
            hud.update(progress: hold.progress)
        }
    }

    private func cancelHold() {
        timer?.invalidate()
        timer = nil
        hold.cancel()
        hud.hide()
    }
}
