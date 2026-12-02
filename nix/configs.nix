# The configuration file that each tool gets (FY-0037), chosen by config of
# lib-atom (FY-0040): the project's file at a standard path at its root, else
# the default of the atom, either one as a store path of its own. Project
# files that configure a tool in a form the atom does not pass to it fail
# evaluation with a message that names them. Each entry also exposes paths
# for passthru.flakeyard.toolConfigs (FY-0044). project is the project's
# source, which for a git flake holds only tracked files.
{
  lib,
  root,
  shared,
  project,
}:
let
  chosen = shared.config {
    inherit lib project;
    atom = "atom-markdown";
  };
  markdownlints = [
    ".markdownlint.json"
    ".markdownlint.jsonc"
    ".markdownlint.yaml"
    ".markdownlint.yml"
    ".markdownlintrc"
  ];
  # A line that sets extends.
  extends =
    line:
    let
      found = builtins.match "(.*[{,])?[[:space:]]*[\"']?extends[\"']?[[:space:]]*:[[:space:]]*(.*)" line;
      # Nothing, a comment, or null or ~ before anything but a name.
      unset = text: builtins.match "[[:space:]]*|(#|//).*|(null|~)([^[:alnum:]_].*)?" text != null;
    in
    found != null && !unset (lib.last found);
in
{
  # The standard names, unsupported forms and ignore file of prettier, from
  # lib-atom, which atom-data-formats also takes (FY-0040, FY-0044).
  prettier = chosen (
    {
      tool = "prettier";
      default = root + "/config/prettier.json";
    }
    // shared.prettier { inherit lib project; }
  );
  markdownlint = chosen {
    tool = "markdownlint";
    default = root + "/config/markdownlint.json";
    # The files that markdownlint-cli finds in the working directory.
    names = markdownlints;
    # markdownlint-cli resolves extends of the file of -c against its
    # directory, a store path without the file it names, and fails with
    # ENOENT. Every form may hold comments, JSONC or YAML, which Nix does
    # not parse, so the atom looks for the key extends with a value other
    # than null on one line, at its start or after { or a comma; a value on
    # a later line is not detected.
    unsupported = map (name: {
      inherit name;
      label = "${name} (extends)";
      when = path: lib.any extends (lib.splitString "\n" (builtins.readFile path));
    }) markdownlints;
    ignores = [ ".markdownlintignore" ];
  };
  lychee = chosen {
    tool = "lychee";
    default = root + "/config/lychee.toml";
    names = [ "lychee.toml" ];
    ignores = [ ".lycheeignore" ];
  };
}
