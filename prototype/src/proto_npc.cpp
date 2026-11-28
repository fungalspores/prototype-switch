// Prototype (Switch): ambient NPC density.
//
// The generated code routes the game's ambient density and max-ambient constants
// through this function (tools/prepare_proto_codegen.py). 0.10 is the measured
// Switch default: 0.25 costs about 4 FPS of median frame rate in the city.
#include <algorithm>
#include <cstdint>

#include <rex/cvar.h>
#include <rex/logging.h>

REXCVAR_DEFINE_DOUBLE(proto_npc_density, 0.10, "Prototype",
                      "Ambient NPC density, 0.0..1.0. 0.10 is the measured Switch default; "
                      "higher values cost frame rate")
    .range(0.0, 1.0)
    .lifecycle(rex::cvar::Lifecycle::kInitOnly);

extern "C" float proto_npc_density() {
  return static_cast<float>(std::clamp(REXCVAR_GET(proto_npc_density), 0.0, 1.0));
}
