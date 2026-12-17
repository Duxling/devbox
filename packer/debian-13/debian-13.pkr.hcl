packer {
  required_plugins {
    hyperv = {
      version = ">= 1.1.0"
      source  = "github.com/hashicorp/hyperv"
    }
    vagrant = {
      version = ">= 1.1.0"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

source "hyperv-iso" "debian13" {
  vm_name            = "packer-debian-13"
  generation         = 2
  enable_secure_boot = false
  switch_name        = "Default Switch"

  iso_url      = "https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.8.0-amd64-netinst.iso"
  iso_checksum = "sha256:3770c7a54890f7574a68a8b402e553806a81d6bccfb379554caad3a9a857931e"

  cpus      = 2
  memory    = 2048
  disk_size = 20480

  http_directory = "http"

  ssh_username = "vagrant"
  ssh_password = "vagrant"
  ssh_timeout  = "30m"

  boot_wait = "5s"
  boot_command = [
    "<wait3s>",
    "c<wait>",
    "linux /install.amd/vmlinuz ",
    "auto=true ",
    "priority=critical ",
    "url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed.cfg ",
    "hostname=debian13 ",
    "domain=localdomain ",
    "interface=auto ",
    "fb=false ",
    "debconf/frontend=noninteractive ",
    "--- <enter>",
    "initrd /install.amd/initrd.gz<enter>",
    "boot<enter>"
  ]

  shutdown_command = "echo 'vagrant' | sudo -S shutdown -P now"
}

build {
  sources = ["source.hyperv-iso.debian13"]

  provisioner "shell" {
    execute_command = "echo 'vagrant' | {{ .Vars }} sudo -S -E bash '{{ .Path }}'"
    inline = [
      "set -euo pipefail",
      "echo 'vagrant ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/vagrant",
      "chmod 0440 /etc/sudoers.d/vagrant",
      "mkdir -p /home/vagrant/.ssh",
      "curl -fsSL https://raw.githubusercontent.com/hashicorp/vagrant/main/keys/vagrant.pub -o /home/vagrant/.ssh/authorized_keys",
      "chmod 700 /home/vagrant/.ssh && chmod 600 /home/vagrant/.ssh/authorized_keys",
      "chown -R vagrant:vagrant /home/vagrant/.ssh",
      "apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y hyperv-daemons",
      "apt-get clean && rm -rf /var/lib/apt/lists/*",
      "fstrim -av || true"
    ]
  }

  post-processor "vagrant" {
    output = "output/debian-13-hyperv.box"
  }
}
