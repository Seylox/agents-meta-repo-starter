# handback-core

The comparison engine behind every Handback product. Two captures of the same object in, a list of
what appeared and what disappeared out. `CompareConfig` is the shared configuration schema; its
`SCHEMA_VERSION` is what every SDK pins.

In the real world this is C++ pulled in as a submodule. Here it is a Python package so the demo
runs on any laptop. The structure is the point, not the language.
