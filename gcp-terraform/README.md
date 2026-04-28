# GCP Terraform: VPC with public and private subnets + VMs

This Terraform configuration creates:

- 1 VPC
- 1 public subnet (10.0.1.0/24)
- 1 private subnet (10.0.2.0/24)
- Firewall rules to allow SSH to public VM and internal traffic
- Cloud Router + Cloud NAT so private instances can access the internet
- 1 public VM with external IP in the public subnet
- 1 private VM without external IP in the private subnet

Usage

1. Install and configure Terraform (>= 1.0) and authenticate with GCP:

   - Install Terraform: https://learn.hashicorp.com/terraform/getting-started/install
   - Authenticate with gcloud and set application default credentials:

     ```powershell
     gcloud auth login
     gcloud config set project YOUR_PROJECT_ID
     gcloud auth application-default login
     ```

2. Edit `terraform.tfvars` or pass variables on the command line. Minimal recommended vars in `terraform.tfvars`:

   ```hcl
   project = "your-gcp-project-id"
   region  = "us-central1"
   zone    = "us-central1-a"

   # Optionally provide SSH username and public key so you can SSH into VMs
   ssh_username  = "your_user"
   ssh_public_key = "ssh-rsa AAAA... your_email@example.com"
   ```

   If you omit `ssh_public_key`, instances will be created without your SSH key in metadata; you can still use the serial console or other methods to access.

3. Initialize and apply (from this directory):

   ```powershell
   terraform init
   terraform apply -var-file="terraform.tfvars"
   ```

4. After apply, the output will include the public VM's external IP. SSH to the public VM:

   ```powershell
   ssh your_user@<public_vm_external_ip>
   ```

   To reach the private VM from the public VM (bastion-like), SSH from the public VM to the private VM's internal IP:

   ```bash
   ssh your_user@10.0.2.x
   ```

Notes

- This config uses Cloud NAT so the private VM can reach the internet for package updates. If you prefer a NAT VM or a different access pattern (bastion-only), adjust the configuration.
- The provider uses Application Default Credentials. Alternatively, you can configure a service account key via environment variables.
