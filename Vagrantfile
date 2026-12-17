# Set DEVBOX_BOX_URL to your GitHub Release asset URL (or local .box path) before running `vagrant up --provider=hyperv`.
Vagrant.configure("2") do |config|
  distro = ENV.fetch("DEVBOX_DISTRO", "ubuntu2204")
  version = ENV.fetch("DEVBOX_VERSION", "4.3.12")
  default_box = distro == "debian13" ? "debian-13-hyperv.box" : "generic-#{distro}-hyperv-#{version}.box"
  default_url = "https://github.com/Duxling/devbox/releases/download/boxes/#{default_box}"

  config.vm.box = "devbox-#{distro}-hyperv"
  config.vm.box_url = ENV.fetch("DEVBOX_BOX_URL", default_url)
  config.vm.network "public_network", bridge: ENV.fetch("DEVBOX_SWITCH", "Default Switch")
  config.vm.synced_folder ".", "/vagrant", disabled: ENV["DEVBOX_SMB"] != "1"

  config.vm.provider "hyperv" do |hv|
    hv.memory = 2048
    hv.cpus = 2
    hv.ip_address_timeout = 240
  end

  config.vm.provision "shell", inline: <<-SHELL
    set -euo pipefail
    if ! command -v podman >/dev/null 2>&1; then
      sudo apt-get update
      sudo DEBIAN_FRONTEND=noninteractive apt-get install -y podman
    fi
    podman --version
  SHELL
end
