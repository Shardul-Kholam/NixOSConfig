{
  description = "Project devShell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          # --- C / C++ / Systems ---
          # clang-tools gcc cmake gdb lldb

          # --- Python ---
          # python3 pyright ruff uv

          # --- Rust ---
          # rustc cargo rust-analyzer clippy rustfmt

          # --- Security / RE ---
          # nmap gdb radare2 binwalk python3Packages.pwntools
        ];

        shellHook = ''
          echo "devShell loaded"
        '';
      };
    };
}
