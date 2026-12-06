## Overview

This directory contains Ansible configuration, inventory, dependencies, and playbooks used to automate post-provisioning setup.

The available playbooks are:

- `configure-eks.yaml`
- `install-helm.yaml`
- `install-ingress.yaml`
- `site.yaml`

Read each playbook before execution to confirm its tasks, target hosts, variables, privilege requirements, and whether it installs tools locally or on remote hosts. `site.yaml` may orchestrate other playbooks; verify its contents before running it.

## Directory layout

```text
ansible/
├── ansible.cfg
├── inventory/
│   └── hosts.ini
├── playbooks/
│   ├── configure-eks.yaml
│   ├── install-helm.yaml
│   ├── install-ingress.yaml
│   └── site.yaml
└── requirements.txt
```

## Prerequisites

- Ubuntu machine with Python 3 and pip.
- Ansible.
- AWS CLI v2 and valid AWS credentials if the playbooks interact with EKS/AWS.
- `kubectl` and a valid kubeconfig if tasks manage Kubernetes.
- SSH connectivity and suitable credentials if tasks target remote hosts.
- Required Ansible collections/roles listed in `requirements.txt` or referenced by the playbooks.

Check installed tools:

```bash
python3 --version
pip3 --version
ansible --version
aws --version
kubectl version --client
```

## Install Ansible in a virtual environment

From this directory:

```bash
cd ansible
sudo apt update
sudo apt install -y python3 python3-venv python3-pip
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
pip install ansible
```

Install Python dependencies if `requirements.txt` contains them:

```bash
pip install -r requirements.txt
```

If the project uses Ansible collections, inspect the requirements file and install the declared collections, for example:

```bash
ansible-galaxy collection install -r requirements.yml
```

Only run that command if the corresponding `requirements.yml` exists. Do not confuse Python `requirements.txt` with Ansible Galaxy requirements.

## Configure inventory

Review:

```bash
cat ansible.cfg
cat inventory/hosts.ini
```

Update inventory hostnames, connection settings, and variables for the actual environment. Do not commit private keys, passwords, or tokens.

Validate inventory:

```bash
ansible-inventory -i inventory/hosts.ini --list
ansible-inventory -i inventory/hosts.ini --graph
```

Test connectivity where applicable:

```bash
ansible all -i inventory/hosts.ini -m ping
```

The `ping` module tests Ansible connectivity; it is not an ICMP network ping. For a localhost-only or Kubernetes API workflow, inspect the inventory and playbook targets before expecting remote SSH hosts.

## Inspect and run playbooks

List tasks before execution:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/configure-eks.yaml --list-tasks
ansible-playbook -i inventory/hosts.ini playbooks/install-helm.yaml --list-tasks
ansible-playbook -i inventory/hosts.ini playbooks/install-ingress.yaml --list-tasks
ansible-playbook -i inventory/hosts.ini playbooks/site.yaml --list-tasks
```

Run the required playbook after checking its variables and targets:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/configure-eks.yaml
ansible-playbook -i inventory/hosts.ini playbooks/install-helm.yaml
ansible-playbook -i inventory/hosts.ini playbooks/install-ingress.yaml
```

If `site.yaml` is the intended orchestration entry point, use it only after reviewing its task/import order:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/site.yaml
```

Use `--check --diff` for a dry-run where the modules support check mode:

```bash
ansible-playbook -i inventory/hosts.ini playbooks/site.yaml --check --diff
```

## Verification

```bash
ansible --version
kubectl get nodes -o wide
kubectl get pods -A
kubectl get ingressclass
helm version
```

Run only the checks relevant to the tools and resources the playbooks are intended to configure.

## Troubleshooting

- **Python interpreter errors:** activate the virtual environment and verify the interpreter configured for the target.
- **SSH unreachable:** verify inventory hostname, SSH user, key permissions, security groups, and network path.
- **Kubernetes authentication failure:** verify kubeconfig context and AWS identity.
- **Missing collection/module:** install the collection required by the playbook.
- **Privilege escalation failure:** verify `become` configuration and authorized sudo access.
- **Playbook variable undefined:** inspect group/host vars, defaults, and required extra variables.

## Cleanup

Ansible itself generally does not remove all resources it configures. Review the playbook tasks and use the appropriate Kubernetes or Terraform cleanup procedure. Do not assume rerunning an installation playbook is equivalent to uninstalling its components.

## References

- [Ansible documentation](https://docs.ansible.com/)
- [Ansible installation guide](https://docs.ansible.com/ansible/latest/installation_guide/)