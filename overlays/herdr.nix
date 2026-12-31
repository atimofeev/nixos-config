final: _prev:
let
  # Pin the Herdr 0.9.5 recipe independently of the shared llm-agents input.
  llmAgents = builtins.getFlake "github:numtide/llm-agents.nix/2bc8d3a15ef31587a65e7e3804a087eac103b169";
in
{
  herdr = llmAgents.packages.${final.stdenv.hostPlatform.system}.herdr.overrideAttrs (old: {
    # Remove once Herdr ships native link passthrough with mouse capture (PR #5457).
    patches = (old.patches or [ ]) ++ [
      (final.fetchurl {
        name = "herdr-pr-5457.diff";
        url = "https://github.com/herdrdev/herdr/compare/9168dd332303cfe0d0beedfdc5a3ee6506c9a0e5...e1259a0fe614ba7bf82d8314e44eb4a182b169d8.diff";
        hash = "sha256-CHtrqqHOpbCyYSaAXmEDxIzFrdxNSddId3fEgLZFVBw=";
      })
    ];
  });
}
