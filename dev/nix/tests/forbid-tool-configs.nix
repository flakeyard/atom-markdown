# End-to-end integration of passthru.flakeyard.toolConfigs with
# atom-workspace's workspace.forbidToolConfigs (FY-0044): a clean project
# passes checks.workspace-tool-configs, while fixtures with configuration or
# ignore files fail at build time and name those files.
{ fixture, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      forbid =
        name:
        (fixture {
          inherit name;
          module.workspace.forbidToolConfigs = true;
        }).checks.${system}.workspace-tool-configs;
      clean = forbid "good";
      lycheeConfig = pkgs.testers.testBuildFailure (forbid "configs/lychee");
      ignores = pkgs.testers.testBuildFailure (forbid "ignores");
    in
    {
      checks.test-forbid-tool-configs = pkgs.runCommand "test-forbid-tool-configs" { } ''
        test -e ${clean}
        grep -F -- '- lychee.toml' ${lycheeConfig}/testBuildFailure.log
        grep -F -- '- .lycheeignore' ${ignores}/testBuildFailure.log
        grep -F -- '- .markdownlintignore' ${ignores}/testBuildFailure.log
        grep -F -- '- .prettierignore' ${ignores}/testBuildFailure.log
        touch $out
      '';
    };
}
