{
  pkgs,
  ...
}:
{
  # Curated terminal QoL & developer tooling for Kestrel Cloud Agent VMs.
  #
  # IMPORTANT BOUNDARY — Do NOT add tools managed by infinity-core's
  # deploy/ci-tools.lock.json (go, rust/cargo, bun, kubectl, helm, opentofu,
  # golangci-lint, actionlint, shellcheck, gitleaks, kubeconform, argocd, kind)
  # or Cursor's authenticated /exec-daemon/gh wrapper.
  home.packages = with pkgs; [
    # Modern file, search, and diff ergonomics
    bat
    difftastic
    duf
    dust
    eza
    fd
    fzf
    ripgrep

    # Structured data, HTTP, and code inspection
    ast-grep
    hyperfine
    jless
    jq
    tokei
    websocat
    xh

    # Kubernetes QoL (read/navigation helpers; kubectl & helm come from ci-tools.lock.json)
    kubectx
    stern

    # Rust build & audit QoL (rustc/cargo come from ci-tools.lock.json)
    cargo-audit
    cargo-deny
    cargo-nextest
    sccache

    # Terminal flare
    fortune
    lolcat
  ];
}
