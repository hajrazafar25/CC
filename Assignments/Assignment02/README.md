Assignment 02: Terraform AWS Infrastructure
1. Project Overview
This project deploys an AWS infrastructure using Terraform. It contains one Nginx reverse proxy and three Apache backend servers in the Singapore AWS region.

The Nginx server distributes incoming HTTP requests between two primary Apache servers. The third Apache server acts as a backup server.

The project also demonstrates HTTPS, SSL certificates, load balancing, caching, backend failover, custom error pages, request rate limiting, and backend health monitoring.

2. Architecture Diagram
                 Internet
                    |
                    |
             Internet Gateway
                    |
                    |
              Public Subnet
              10.0.10.0/24
                    |
          -----------------------
          |                     |
       Nginx Proxy           Apache Servers
       Port 443                  |
       Port 80              ------------
          |                  |     |    |
          |                web-1 web-2 web-3
          |                Primary Primary Backup
          |
      HTTPS Requests
          |
      Load Balancing
          |
      Cache and Failover


All four EC2 instances are deployed in the same public subnet
and Availability Zone.

Nginx communicates with Apache using private IP addresses.
3. Technologies Used
- AWS EC2
- AWS VPC
- AWS Internet Gateway
- AWS Security Groups
- Terraform
- Nginx
- Apache HTTP Server
- Bash
- Linux
- SSH
- HTTPS and SSL
4. AWS Configuration
AWS Region: ap-southeast-1

Availability Zone: ap-southeast-1a

VPC CIDR: 10.0.0.0/16

Public Subnet CIDR: 10.0.10.0/24

Instance Type: t3.micro

Operating System: Amazon Linux 2023
5. Project Structure
project/
|
|-- README.md
|-- main.tf
|-- variables.tf
|-- outputs.tf
|-- locals.tf
|-- terraform.tfvars.example
|-- .gitignore
|
|-- modules/
|   |-- networking/
|   |   |-- main.tf
|   |   |-- variables.tf
|   |   |-- outputs.tf
|   |
|   |-- security/
|   |   |-- main.tf
|   |   |-- variables.tf
|   |   |-- outputs.tf
|   |
|   |-- webserver/
|       |-- main.tf
|       |-- variables.tf
|       |-- outputs.tf
|
|-- scripts/
    |-- apache-setup.sh
    |-- nginx-setup.sh
    |-- backend-health-check.sh


6. Terraform Modules
Networking Module
The root main.tf creates the VPC using aws_vpc.myapp_vpc.

The VPC enables DNS support and DNS hostnames.

The root configuration passes two important values to
the networking module:
- aws_vpc.myapp_vpc.id
- aws_vpc.myapp_vpc.default_route_table_id
The networking module creates:
- Public subnet
- Internet Gateway
- Default route table
The subnet uses the VPC's main route table.

The route table contains the IPv4 default route
0.0.0.0/0 pointing to the Internet Gateway.

This allows instances in the public subnet to communicate
with the internet.
Security Module
The security module creates two security groups.

Nginx Security Group:
- SSH port 22 from the Codespace IP.
- HTTP port 80.
- HTTPS port 443.
- Outbound traffic allowed.
Backend Security Group:
- SSH port 22 from the Codespace IP.
- HTTP port 80 only from the Nginx security group.
- Outbound traffic allowed.
Backend HTTP traffic is restricted to Nginx.
Webserver Module
The reusable webserver module creates EC2 instances.

It accepts configuration values such as:
- Instance name
- Instance type
- AMI ID
- Availability Zone
- Subnet ID
- Security group ID
- Public SSH key
- User Data script
- Common tags
It creates a unique EC2 key pair for each instance.

IMDSv2 is required for instance metadata access.

The module provides:
- Instance ID
- Public IP
- Private IP
The module is reused for the Nginx proxy and three Apache
backend servers.
7. Backend Configuration
The three backend servers are:
Server	Private IP	Role
web-1	10.0.10.189	Primary
web-2	10.0.10.52	Primary
web-3	10.0.10.228	Backup
Nginx uses the private IP addresses of the Apache servers.

The two primary servers receive normal load-balanced traffic.

The third server uses the backup directive.

It receives traffic when both primary servers are unavailable.
8. Deployment Instructions
Open the Codespace terminal and enter the project directory.

Initialize Terraform:
terraform init


Format the configuration:
terraform fmt -recursive


Validate the configuration:
terraform validate


Review the infrastructure plan:
terraform plan


Deploy the infrastructure:
terraform apply


Review the outputs:
terraform output


9. Nginx Configuration
Nginx acts as a reverse proxy.

It provides:
- HTTPS support
- SSL certificate verification
- Load balancing
- Backup server failover
- Response caching
- Security headers
- HTTP to HTTPS redirection
- Custom error pages
- Request rate limiting
The Nginx configuration uses port 443 for HTTPS.

HTTP requests on port 80 are redirected to HTTPS.
10. Testing and Results
The following tests were performed:
1. Terraform initialization and validation.
2. AWS infrastructure deployment.
3. Apache backend verification.
4. Nginx health check.
5. HTTPS certificate verification.
6. Load balancing between web-1 and web-2.
7. Cache MISS and HIT verification.
8. Backend failure testing.
9. Backup activation using web-3.
10. Restoration of Apache services.
11. SSL certificate and security header verification.
12. HTTP to HTTPS redirection.
13. Custom 404 and 502 error pages.
14. HTTP 429 rate limiting.
15. Backend health monitoring.
The tests demonstrate that the infrastructure works
as expected.
11. Health Monitoring
The script scripts/backend-health-check.sh checks all
three backend servers using their private IP addresses.

It performs HTTP health checks every 30 seconds.

It records HEALTHY or FAILED status.

Failure messages are also sent to the Linux system log.

The health log is stored at:

/var/log/assignment02-backend-health.log
12. Log Locations
Nginx access log:

/var/log/nginx/access.log

Nginx error log:

/var/log/nginx/error.log

Backend health log:

/var/log/assignment02-backend-health.log

Cloud initialization log:

/var/log/cloud-init-output.log

Apache service status:

systemctl status httpd

Nginx service status:

systemctl status nginx
13. Backup and Failover Testing
The backup test demonstrates that web-3 can serve requests
when both primary Apache servers are unavailable.

After stopping Apache on web-1 and web-2, Nginx routes
requests to web-3.

When the primary services are restored, normal load
balancing resumes.
14. Limitations
The project uses one Nginx proxy in one Availability Zone.

If this proxy or its Availability Zone becomes unavailable,
the application cannot receive requests through that proxy.

A production system would benefit from multiple proxy
instances across Availability Zones and a highly available
load balancer.
15. Troubleshooting
Nginx returns 502
Check the upstream private IP addresses.

Check the backend security group rules.

Check Apache status:

systemctl status httpd
HTTPS verification fails
Check the SSL certificate and its IP Subject Alternative Name.

Make sure the certificate belongs to the current Nginx instance.
Cache does not show HIT
Repeat the same URL with the same query string.

Inspect the Nginx access log.
Terraform validation fails
Run:

terraform fmt -recursive
terraform validate

Check variable names, module inputs and outputs.
16. Security Considerations
- Private SSH keys are not committed to GitHub.
- Terraform state files are ignored by Git.
- SSH access is restricted to the Codespace IP.
- Backend HTTP access is restricted to the Nginx security group.
- IMDSv2 is required.
- HTTPS is enabled on the proxy.
- Sensitive files are excluded through .gitignore.
17. Resource Cleanup
After completing the tests, the infrastructure was
removed using:

terraform destroy

The Terraform state was checked using:

terraform state list

The AWS console was checked to verify that the assignment
instances and networking resources were removed.
18. Conclusion
This assignment demonstrates infrastructure automation
using Terraform and AWS.

Reusable Terraform modules were used to deploy networking,
security groups, one Nginx proxy and three Apache backends.

Nginx provided load balancing, HTTPS, caching, failover,
custom error handling and request rate limiting.

Backend health monitoring was also implemented.

Finally, the AWS resources were destroyed to prevent
unnecessary cloud charges.
