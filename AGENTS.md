Commit early, Commit often.
Write code like it's going to be read by someone who is going to maintain it.
Every Nix module starts with a concise, standalone header that explains its
responsibility without relying on where it is imported.
This repository does not require tests, unless explicitly asked.
The root README provides a project overview and entry points. Keep configuration
details with the relevant module, adding prose only when it explains a necessary
decision or usage requirement.

Before adding an integration, identify the capability's owner, its consumers,
and the project's intended boundary between them. Inspect existing mechanisms
and architectural intent; a technically working connection is not sufficient
if it bypasses that boundary.

Keep capability-specific setup with its owner and have consumers depend on the
intended interface. When a shared integration mechanism exists, extend it rather
than wiring each consumer directly to the implementation. A consumer should not
need to know how a capability is implemented or repeat its setup. Local runtime
requirements belong behind the interface, not in consumer-specific configuration.

Choose the smallest change that preserves this ownership and dependency
direction. If the intended boundary cannot meet a concrete requirement, explain
the limitation and resolve the architectural conflict before introducing a
parallel integration path. Add new shared abstractions only for a demonstrated
need.
