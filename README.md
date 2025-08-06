# 📬 ETL-to-Email Bot: Daily/Weekly Summary Reporter

A serverless, automated reporting bot that sends you a **daily or weekly summary of your GitHub activity** via email — built using **AWS Lambda, Amazon SES, and Terraform**.

This project is **100% free tier eligible**, fully customizable, and perfect for developers who want to stay informed, showcase their contributions, or automate personal reports.

---

## 🚀 Features

✅ **Automated Reports** – Daily or weekly summaries delivered to your inbox  
✅ **GitHub Stats** – Total repos, stars, top project, newest repo, and top language  
✅ **Rich HTML Emails** – Professional, responsive design with your GitHub profile picture  
✅ **Multiple Recipients** – Send to yourself, team members, or stakeholders  
✅ **Customizable Schedule** – Choose daily or weekly, and set the delivery time  
✅ **Local Time Display** – Shows date/time in your timezone (e.g., IST, EST)  
✅ **Terraform IaC** – Infrastructure as Code for easy deployment and reuse  
✅ **AWS Free Tier** – Runs entirely within AWS Free Tier limits  
✅ **Open Source & Reusable** – Easy to fork, customize, and share

---

## 📨 Sample Email

![Email Preview](screenshots/email-preview.png)

> **GitHub Weekly Report**  
> Generated on August 06, 2025 at 12:30 PM (IST)  
>  
> - Total Repositories: 12  
> - Total Stars: 48  
> - Top Project: `AI-Powered-Resume-Analyzer` (23 ⭐)  
> - Newest: `voice-assistant` (45 days ago)  
> - Top Language: Python  

---

## 🔧 Tech Stack

| Component | Technology |
|--------|------------|
| Compute | AWS Lambda (Python 3.12) |
| Email | Amazon SES (Simple Email Service) |
| Scheduling | Amazon EventBridge (CloudWatch Events) |
| Infrastructure | Terraform (IaC) |
| Data Source | GitHub Public API |
| Packaging | `pip install -t .` + ZIP deployment |
| Timezone Support | `pytz` |
| CI/CD (Optional) | GitHub Actions |

---

## 🛠️ Prerequisites

Before deploying, ensure you have:

- ✅ **AWS Account** – [Sign up for free](https://aws.amazon.com/free/)
- ✅ **AWS CLI** – [Install AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- ✅ **Terraform** – [Install Terraform](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli)
- ✅ **Python 3.12** – [Install Python](https://www.python.org/downloads/)
- ✅ **GitHub Account** – Your public profile will be used for stats
- ✅ **Verified Emails in Amazon SES** – Both sender and recipient must be verified (in sandbox mode)

---

## 📥 Deploy Step-by-Step

### 1. Clone the Repository

```bash
git clone https://github.com/aravindhm97/aws-lambda-daily-email-reporter.git
cd aws-lambda-daily-email-reporter
```

### 2. Run build file to Install Python Dependencies and Build the Deployment ZIP

```bash
./build.sh
```

✅ This creates `lambda_function.zip` with all required files.

### 3. Configure AWS Credentials

Set up AWS credentials with permissions for:

- Lambda
- SES
- IAM
- EventBridge
- SSM (optional)

```bash
aws configure
```

Or set environment variables:

```bash
export AWS_ACCESS_KEY_ID=your_access_key
export AWS_SECRET_ACCESS_KEY=your_secret_key
export AWS_DEFAULT_REGION=ap-south-1
```

### 4. Verify Emails in Amazon SES

Go to [AWS SES Console](https://ap-south-1.console.aws.amazon.com/ses/home#/account) in `ap-south-1`:

1. Click Email Addresses → Verify a New Email Address
2. Verify:
 - Sender: aravindhkumarm.1997@gmail.com
 - Recipient(s): makmr96@gmail.com, etc.
3. Confirm the verification emails in your inbox
> 🔐 Required in SES Sandbox Mode

### 5. Customize Configuration (Optional)

Edit `terraform.tfvars` to override defaults:

```bash
sender_email       = "aravindhkumarm.1997@gmail.com"
recipient_emails   = ["makmr96@gmail.com", "friend@example.com"]
github_username    = "aravindhm97"
report_frequency   = "weekly"        # "daily" or "weekly"
report_hour_utc    = 7               # 7:00 AM UTC = 12:30 PM IST
display_timezone   = "Asia/Kolkata"
display_date_format = "MMMM %d, %Y"
lambda_function_name = "github-summary-reporter"
```

> 💡 Create `terraform.tfvars` if it doesn’t exist. Add it to `.gitignore`.

### 6. Deploy with Terraform

```bash
# Initialize Terraform
terraform init

# See what will be created
terraform plan

# Deploy everything
terraform apply
```

✅ This creates:

- Lambda function
- IAM role with permissions
- EventBridge rule (scheduled trigger)
- Permission for EventBridge to invoke Lambda

### 7. Test the Function

Go to:

- **AWS Console → Lambda → github-summary-reporter → Test**
- Use event: `{}`
Check **CloudWatch Logs** for:

```bash
Report sent to 2 recipients!
```

📧 You should receive the email within seconds.

### 8. Monitor & Maintain

- **Logs:** CloudWatch → Log groups → `/aws/lambda/github-summary-reporter`
- **Schedule:** EventBridge → Rules → `report-trigger-weekly`
- **Update:** Change config → rebuild ZIP → `terraform apply`

---

## 🔄 Toggle Daily vs Weekly

Edit `terraform.tfvars`:

```bash
report_frequency = "daily"   # or "weekly"
```

Then:

```bash
terraform apply
```

✅ The EventBridge rule will update automatically.

## 🧩 Project Structure

```bash
aws-lambda-daily-email-reporter/
├── main.tf                   # Terraform: Lambda, SES, EventBridge
├── variables.tf              # Input variables with validation
├── terraform.tfvars          # Your config (not in git)
├── lambda/
│   ├── lambda_function.py    # Python: ETL + email logic
│   └── templates/
│       └── report.html       # HTML email template
├── lambda-package/           # Working dir (not in git)
├── lambda_function.zip       # Deployment package
├── .gitignore
├── README.md
└── screenshots/              # Email preview
```

## 🔐 Security Best Practices

- ✅ Never commit `terraform.tfvars` or secrets
- ✅ Use IAM roles with least privilege
- ✅ Keep `lambda_function.zip` out of git (add to `.gitignore`)
- ✅ Use GitHub Secrets for CI/CD

## 🚀 Future Enhancements

- Add Slack or Teams support
- Support Google Sheets or Notion
- Generate PDF reports
- Add "Unsubscribe" link
- Multi-user support
- CI/CD with GitHub Actions

## 🙌 Acknowledgements

Built by [@aravindhm97](https://github.com/aravindhm97)

Inspired by automation enthusiasts and DevOps best practices.
