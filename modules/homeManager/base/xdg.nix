{ config, ... }:

{

  home.preferXdgDirectories = true;

  # Force applications to comply with the XDG Base Directory specification
  # https://wiki.archlinux.org/title/XDG_Base_Directory
  #
  # Note: Avoid modules whose home/data options write into `home.file` using
  # `xdg.dataHome` (e.g. `programs.cargo.cargoHome`, `programs.gradle.home`), as
  # hosts like `makcpu1` place `xdg.dataHome` outside `home.homeDirectory`.
  home.sessionVariables = {
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${config.xdg.configHome}/java";
    ANALYZER_STATE_LOCATION_OVERRIDE = "${config.xdg.cacheHome}/dartServer";
    ANDROID_HOME = "${config.xdg.dataHome}/android/sdk";
    ANDROID_USER_HOME = "${config.xdg.dataHome}/android";
    ANSIBLE_CONFIG = "${config.xdg.configHome}/ansible.cfg";
    ANSIBLE_GALAXY_CACHE_DIR = "${config.xdg.cacheHome}/ansible/galaxy_cache";
    ANSIBLE_HOME = "${config.xdg.dataHome}/ansible";
    ANSIBLE_LOCAL_TEMP = "${config.xdg.cacheHome}/ansible/tmp";
    ANSIBLE_SSH_CONTROL_PATH_DIR = "${config.xdg.cacheHome}/ansible/cp";
    BUNDLE_USER_CACHE = "${config.xdg.cacheHome}/bundle";
    BUNDLE_USER_CONFIG = "${config.xdg.configHome}/bundle/config";
    BUNDLE_USER_PLUGIN = "${config.xdg.dataHome}/bundle";
    CARGO_HOME = "${config.xdg.dataHome}/cargo";
    CHECKPOINT_DISABLE = "1";
    CP_HOME_DIR = "${config.xdg.cacheHome}/cocoapods";
    DOCKER_CONFIG = "${config.xdg.configHome}/docker";
    DOTNET_CLI_HOME = "${config.xdg.dataHome}/dotnet";
    GEM_HOME = "${config.xdg.dataHome}/gem";
    GEM_SPEC_CACHE = "${config.xdg.cacheHome}/gem";
    GRADLE_USER_HOME = "${config.xdg.dataHome}/gradle";
    IPYTHONDIR = "${config.xdg.configHome}/ipython";
    JUPYTER_CONFIG_DIR = "${config.xdg.configHome}/jupyter";
    JUPYTER_PLATFORM_DIRS = "1";
    KERAS_HOME = "${config.xdg.stateHome}/keras";
    KUBECACHEDIR = "${config.xdg.cacheHome}/kube";
    KUBECONFIG = "${config.xdg.configHome}/kube/config";
    MC_CONFIG_DIR = "${config.xdg.configHome}/mc";
    NODE_REPL_HISTORY = "${config.xdg.stateHome}/node/repl_history";
    NPM_CONFIG_CACHE = "${config.xdg.cacheHome}/npm";
    PGPASSFILE = "${config.xdg.configHome}/pg/pgpass";
    PGSERVICEFILE = "${config.xdg.configHome}/pg/pg_service.conf";
    PSQL_HISTORY = "${config.xdg.stateHome}/psql_history";
    PSQLRC = "${config.xdg.configHome}/pg/psqlrc";
    PUB_CACHE = "${config.xdg.cacheHome}/pub";
    PULSE_COOKIE = "${config.xdg.configHome}/pulse/cookie";
    PYTHON_HISTORY = "${config.xdg.stateHome}/python_history";
    TALOSCONFIG = "${config.xdg.configHome}/talos/config";
    TERMINFO = "${config.xdg.dataHome}/terminfo";
    TF_CLI_CONFIG_FILE = "${config.xdg.configHome}/terraform/terraformrc";
    TFLINT_PLUGIN_DIR = "${config.xdg.dataHome}/tflint/plugins";
    TUF_ROOT = "${config.xdg.dataHome}/sigstore/root";
    VALKEYCLI_HISTFILE = "${config.xdg.stateHome}/valkey/valkeycli_history";
    VSCODE_EXTENSIONS = "${config.xdg.dataHome}/vscode/extensions";
    WGETRC = "${config.home.homeDirectory}/${config.xdg.configFile."wgetrc".target}";
    XCOMPOSECACHE = "${config.xdg.cacheHome}/X11/xcompose";
  };

  # Native Home Manager modules that respect `home.preferXdgDirectories = true`
  # using `config.xdg.configHome` (safe on all hosts including `makcpu1`)
  programs.github-copilot-cli = {
    enable = true;
    package = null;
  };

  programs.npm = {
    enable = true;
    package = null;
    settings = {
      prefix = "${config.xdg.dataHome}/npm";
      cache = "${config.xdg.cacheHome}/npm";
      init-module = "${config.xdg.configHome}/npm/config/npm-init.js";
      logs-dir = "${config.xdg.stateHome}/npm/logs";
    };
  };

  xdg.enable = true;
  xdg.configFile."wgetrc".text = ''
    hsts-file=${config.xdg.cacheHome}/wget-hsts
  '';

}
