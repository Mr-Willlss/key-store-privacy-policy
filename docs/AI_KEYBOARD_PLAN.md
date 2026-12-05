# On-device AI for Keystore keyboard

Status: evaluation plan only; no model is enabled in the shipped keyboard.

## Goal
Offer optional on-device spelling/proofreading help while preserving Keystore's offline predictions and personal dictionary. Keystore must never send active field text, clipboard content, suggestions, or learned typing history to a remote model service.

## Required approach
1. Keep `SmartKeyboardEngine` and `PersonalKeyboardModel` as the universally available offline path.
2. Evaluate Android's on-device GenAI/AICore APIs as an optional enhancement. Detect feature and model readiness at runtime; do not assume all Android devices support it.
3. Limit requests to explicit user actions or safe, short foreground contexts. Do not stream every keystroke to a model. Apply suggestions only after user selection or a conservative correction rule; preserve the user's explicit undo/revert choice.
4. Provide a setting to disable AI, and a clear status when the device lacks the required runtime/model. Never block keyboard startup on model download.
5. Test latency, memory, battery, punctuation preservation, names, code, URLs, and rejected suggestions on supported devices before release.

## Release gate
Do not ship AI as a required dependency until the target-device support matrix and model delivery/download path are verified. The Galaxy S22 Ultra test target is not established as supported by the current official Gemini Nano supported-device list; confirm with runtime checks on the actual handset.
