# Tech Fest AWS Automation
Terraform creates the infrastructure, Ansible configures the web servers.

## Architecture
```mermaid
flowchart TB
  U[Visitors] -->|HTTP 80| ALB[Application Load Balancer]
  subgraph VPC[VPC 10.0.0.0/16 - ap-south-1]
    subgraph A[Public subnet 10.0.1.0/24 - ap-south-1a]
      S1[Server 1: Ubuntu + Nginx]
    end
    subgraph B[Public subnet 10.0.2.0/24 - ap-south-1b]
      S2[Server 2: Ubuntu + Nginx]
    end
  end
  ALB --> S1
  ALB --> S2
  C[GitHub Codespace: Terraform and Ansible] -->|SSH 22| S1
  C -->|SSH 22| S2
  C -->|state| S3[(S3 bucket)]
```

## Network design
- VPC `10.0.0.0/16`, leaving room for more subnets.
- Two public `/24` subnets in different availability zones, as the ALB needs two.
- One internet gateway and one public route table.
- No private subnets or NAT gateway, to keep cost and complexity low.
- Security group: SSH only from my Codespace IP (/32), HTTP from anywhere. The ALB and servers share this group.

## Web server choice
Nginx: lightweight and simple for a static page. Ansible sends the page with the `template` module and adds each server's hostname.

## Secrets and cost
- `.gitignore` excludes state, `.terraform`, `*.tfvars` and `*.pem`.
- The private key stays in `~/.ssh` and is never committed.
- State is stored in an encrypted S3 backend with lock file.
- `t3.micro` servers (only t2.micro or t3.micro allowed), 2 to 4 servers.
- Resources are tagged and destroyed after use.

## Extra feature
GitHub Actions runs `terraform validate` on every push and pull request.

## How to run
The S3 bucket and the key pair `techfest-key` must already exist.
```bash
echo "my_ip = \"$(curl -s https://checkip.amazonaws.com)/32\"" > terraform/terraform.tfvars
terraform -chdir=terraform init
terraform -chdir=terraform apply
bash ansible/make_inventory.sh
ansible -i ansible/inventory.ini web -m ping
ansible-playbook -i ansible/inventory.ini ansible/playbook.yml
terraform -chdir=terraform output load_balancer_dns
terraform -chdir=terraform destroy
```
