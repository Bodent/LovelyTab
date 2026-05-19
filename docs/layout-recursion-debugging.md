# Layout Recursion Debugging

Date: 2026-05-16

This procedure follows Apple's Xcode breakpoint guidance for bugs that occur in
symbols outside your code, combined with lightweight unified logging from the
app so you can correlate the breakpoint with the user interaction that caused
it.

## Goal

Capture an exact stack trace when AppKit calls `_NSDetectedLayoutRecursion`
instead of relying on the generic console warning alone.

## Apple-Aligned Procedure

1. Open [LovelyBar.xcodeproj](/Users/mrb/Documents/Repositories/LovelyBar/LovelyBar.xcodeproj).
2. Run the `LovelyBar` scheme in `Debug`.
3. Open Xcode's debugger console.
4. Source the LLDB helper:

```lldb
command source /Users/mrb/Documents/Repositories/LovelyBar/script/lldb/layout_recursion_debug.lldb
```

This creates a symbolic breakpoint on `_NSDetectedLayoutRecursion` and adds
debugger commands to print:

- the current thread backtrace
- all thread backtraces
- the current frame variables
- the current AppKit event
- the current key window

5. Reproduce the issue with a focused interaction set:
   - launch the app
   - left-click the arrow item
   - right-click the arrow item
   - open Settings from the menu
   - toggle visibility in Settings
   - reorder managed items in Settings

## Isolation Pass

The current backtrace shows the recursion during a Settings-window frame update,
with no app-owned frame above AppKit. To isolate whether the problem is in the
Settings content tree or in the Settings scene/window itself:

1. In Xcode, open `Product > Scheme > Edit Scheme...`
2. Under `Run > Arguments`, add:

```text
-LovelyBarMinimalSettings
```

3. Run again and reproduce the same Settings-opening flow.

Interpretation:

- If the recursion disappears with `-LovelyBarMinimalSettings`, the issue is in
  the normal `SettingsRootView` content tree.
- If the recursion still happens with `-LovelyBarMinimalSettings`, the issue is
  likely in Settings scene/window behavior rather than the current SwiftUI
  content hierarchy.


6. When the breakpoint hits, inspect:
   - the top non-AppKit frame in the backtrace
   - the `currentEvent` output
   - the recent LovelyBar log messages in Xcode's console

## Xcode UI Alternative

If you prefer the Xcode breakpoint editor:

1. Open the Breakpoint navigator.
2. Add a Symbolic Breakpoint.
3. Set the symbol to `_NSDetectedLayoutRecursion`.
4. Add Debugger Command actions:

```lldb
bt
thread backtrace all
frame variable
expr -l objc++ -O -- (id)[NSApp currentEvent]
expr -l objc++ -O -- (id)[NSApp keyWindow]
```

5. Leave "Automatically continue after evaluating actions" unchecked.

Apple's breakpoint documentation recommends symbolic breakpoints for bugs that
occur in framework symbols outside your code, and breakpoint actions to print
debugger information without modifying app behavior.

## Log Filtering

LovelyBar now emits unified log messages under:

- subsystem: `com.lovelybar.app`
- categories: `AppDelegate`, `StatusItemCluster`

In Xcode's Console, filter on:

- `library:LovelyBar`
- or `subsystem:com.lovelybar.app`

This keeps the event sequence visible around the breakpoint.

## What To Save

When the breakpoint triggers, capture:

1. The first 20 to 40 lines of `thread backtrace all`.
2. The first frame above AppKit that mentions `LovelyBar`.
3. The `currentEvent` line.
4. The last several LovelyBar log lines before the stop.

That gives us the exact event path and the first app-owned frame we need to fix.

## References

- Xcode, "Setting breakpoints to pause your running app"
  - https://developer.apple.com/documentation/xcode/setting-breakpoints-to-pause-your-running-app
- AppKit `NSView.needsLayout`
  - https://developer.apple.com/documentation/appkit/nsview/1526912-needslayout
- Apple Developer Forums, "Layout recursion error message"
  - https://developer.apple.com/forums/thread/806471
