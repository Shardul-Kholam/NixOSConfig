{
    flake.modules.nixos.virtualization = { pkgs, ... }: {
        programs.virt-manager.enable = true;
        virtualisation.podman.enable = true;

        users.users.shard = {
            subUidRanges = [
                {
                    startUid = 100000;
                    count = 65536;
                }
            ];

            subGidRanges = [
                {
                    startGid = 100000;
                    count = 65536;
                }
            ];
        };
        networking.firewall.enable = true;
        networking.nftables.enable = true;

        virtualisation.libvirtd.firewallBackend = "nftables";

        networking.nftables.tables.lab-guard = {
            family = "bridge";
            content = ''
                chain input {
                    type filter hook input priority filter; policy accept;
                    ibrname { "virbr-iso0", "virbr-shr0" } counter drop
                }

                chain output {
                    type filter hook output priority filter; policy accept;
                    obrname { "virbr-iso0", "virbr-shr0" } counter drop
                }

                chain forward {
                    type filter hook forward priority filter; policy accept;
                    ibrname "virbr-iso0" counter drop
                }
            '';
        };

        networking.nftables.tables.lab-route-guard = {
            family = "inet";
            content = ''
                chain input {
                    type filter hook input priority -10; policy accept;
                    iifname { "virbr-iso0", "virbr-shr0" } counter drop
                }

                chain output {
                    type filter hook output priority -10; policy accept;
                    oifname { "virbr-iso0", "virbr-shr0" } counter drop
                }

                chain forward {
                    type filter hook forward priority -10; policy accept;
                    iifname { "virbr-iso0", "virbr-shr0" } counter drop
                    oifname { "virbr-iso0", "virbr-shr0" } counter drop
                }
            '';
        };

        virtualisation.libvirtd = {
            enable = true;

            qemu = {
                package = pkgs.qemu_kvm;
                swtpm.enable = true;
                vhostUserPackages = [
                    pkgs.virtiofsd
                ];
            };
        };

        virtualisation.spiceUSBRedirection.enable = true;

        users.users.shard.extraGroups = [
            "kvm"
            "libvirtd"
        ];

        environment.systemPackages = with pkgs; [
            virt-viewer
            virtio-win distrobox
        ];
    };
}
