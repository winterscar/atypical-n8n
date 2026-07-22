{
  inputs = {
    nixos-digitalocean.url = "github:adampoit/nixos-digitalocean";
    deploy-rs.url = "github:serokell/deploy-rs";
  };

  outputs = { self, nixos-digitalocean, deploy-rs, ... }: {
    nixosConfigurations.my-droplet = nixos-digitalocean.lib.mkDigitalOceanSystem {
      system = "x86_64-linux";
      modules = [
        { system.stateVersion = "26.11"; }
        ./n8n.nix
      ];
    };

    deploy.nodes.my-droplet = {
      hostname = "n8n.atypicalcompany.com";
      sshUser = "root";
      # build on the droplet; the local machine is aarch64-darwin
      remoteBuild = true;
      profiles.system = {
        user = "root";
        path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.my-droplet;
      };
    };
  };
}
