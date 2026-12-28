{ config, ... }:

{

  home.preferXdgDirectories = true;

  # Force applications to compliant to XDG directories standard

  home.sessionVariables = {
    _JAVA_OPTIONS = "-Djava.util.prefs.userRoot=${config.xdg.configHome}/java";
    ANALYZER_STATE_LOCATION_OVERRIDE = "${config.xdg.cacheHome}/dartServer";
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
    GEM_HOME = "${config.xdg.dataHome}/gem";
    GEM_SPEC_CACHE = "${config.xdg.cacheHome}/gem";
    KUBECACHEDIR = "${config.xdg.cacheHome}/kube";
    KUBECONFIG = "${config.xdg.configHome}/kube/config";
    NODE_REPL_HISTORY = "${config.xdg.stateHome}/node/repl_history";
    NPM_CONFIG_USERCONFIG = "${config.home.homeDirectory}/${config.xdg.configFile."npm/npmrc".target}";
    PUB_CACHE = "${config.xdg.cacheHome}/pub";
    PYTHON_HISTORY = "${config.xdg.stateHome}/python/history";
    TALOSCONFIG = "${config.xdg.configHome}/talos/config";
    TERMINFO = "${config.xdg.dataHome}/terminfo";
    TFLINT_PLUGIN_DIR = "${config.xdg.dataHome}/tflint/plugins";
    TUF_ROOT = "${config.xdg.dataHome}/sigstore/root";
    VALKEYCLI_HISTFILE = "${config.xdg.stateHome}/valkey/valkeycli_history";
    WGETRC = "${config.home.homeDirectory}/${config.xdg.configFile."wgetrc".target}";
  };

  xdg.enable = true;
  # https://wiki.archlinux.org/title/XDG_Base_Directory
  xdg.configFile."npm/npmrc".text = ''
    prefix=${config.xdg.dataHome}/npm
    cache=${config.xdg.cacheHome}/npm
    init-module=${config.xdg.configHome}/npm/config/npm-init.js
    logs-dir=${config.xdg.stateHome}/npm/logs
  '';
  xdg.configFile."wgetrc".text = ''
    hsts-file=${config.xdg.cacheHome}/wget-hsts
  '';

}
