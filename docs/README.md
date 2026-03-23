# BALR AWS Deployment Documentation

Complete documentation for deploying your BALR application to AWS.

## 📚 Documentation Overview

This folder contains all the guides you need to deploy and maintain your application on AWS.

---

## 🚀 Getting Started

### For First-Time Deployment

**Choose your deployment method:**

#### **Option 1: Manual Deployment (Console Only)** ⭐ **EASIEST FOR BEGINNERS**

1. **[AWS-MANUAL-DEPLOYMENT.md](./AWS-MANUAL-DEPLOYMENT.md)**
   - No CLI required - just browser and your code
   - Step-by-step AWS Console walkthrough
   - Perfect for beginners with limited AWS experience
   - Manual upload via AWS Console
   - Estimated time: 2-3 hours

#### **Option 2: CLI-Based Deployment** (More Advanced)

**[AWS-DEPLOYMENT-GUIDE.md](./AWS-DEPLOYMENT-GUIDE.md)**
- Complete step-by-step AWS setup using CLI
- RDS PostgreSQL configuration
- Elastic Beanstalk deployment with EB CLI
- Amplify setup
- Estimated time: 2-3 hours
- Requires: AWS CLI, EB CLI installation

---

### After Initial Deployment (Both Methods)

**[GITHUB-CICD-SETUP.md](./GITHUB-CICD-SETUP.md)**
- Automated deployments with GitHub Actions
- Monorepo CI/CD configuration
- GitHub Secrets setup
- Estimated time: 30 minutes

**[TROUBLESHOOTING.md](./TROUBLESHOOTING.md)**
- Common issues and solutions
- Debug commands
- Emergency procedures
- Keep this handy!

---

### Standalone Guides

**[AWS-AMPLIFY-DEPLOYMENT.md](./AWS-AMPLIFY-DEPLOYMENT.md)** - Admin Panel Only
- Complete Amplify deployment guide
- GitHub connection walkthrough
- Environment variables setup
- Custom domain configuration
- Perfect if you just want to deploy the frontend

---

## 📖 Quick Links

### AWS Services Used

| Service | Purpose | Cost (Free Tier) | Cost (After) |
|---------|---------|------------------|--------------|
| **RDS PostgreSQL** | Database | FREE (12 months) | $15-20/month |
| **Elastic Beanstalk** | API Hosting | FREE (EC2 included) | $10-15/month |
| **AWS Amplify** | Admin Hosting | FREE (generous limits) | $0.15-2/month |
| **S3** | File Storage | FREE (5GB, 20K requests) | $0.50-5/month |
| **Route 53** (optional) | Custom Domain | - | $12/year |

**Total Monthly Cost:**
- First 12 months: **$10-20/month**
- After free tier: **$25-40/month**

---

## 🎯 Quick Reference Commands

### Elastic Beanstalk (API)

```bash
# Check status
eb status

# View logs
eb logs

# Deploy changes
eb deploy

# SSH into instance
eb ssh

# Set environment variable
eb setenv KEY=value

# Restart application
eb restart

# Terminate environment
eb terminate
```

### AWS CLI

```bash
# Check credentials
aws sts get-caller-identity

# List S3 buckets
aws s3 ls

# View RDS instances
aws rds describe-db-instances

# Check EC2 instances
aws ec2 describe-instances
```

### GitHub Actions

```bash
# View workflows
# Go to: https://github.com/farisaljohari/balr-academy/actions

# Manual trigger
# Actions → Select workflow → Run workflow

# Check secrets
# Settings → Secrets and variables → Actions
```

---

## 🔧 Configuration Files

### Created Configuration Files

```
balr-academy/
├── apps/
│   ├── api/
│   │   ├── Procfile                              # Startup command
│   │   ├── .env.example                          # Environment template
│   │   ├── .ebextensions/
│   │   │   ├── nodecommand.config                # Node.js settings
│   │   │   ├── environment.config                # Environment config
│   │   │   └── https-redirect.config             # HTTPS redirect
│   │   └── .platform/
│   │       └── nginx/conf.d/
│   │           └── custom.conf                   # Nginx config
│   │
│   └── admin/
│       ├── amplify.yml                           # Amplify build config
│       └── .env.example                          # Environment template
│
├── .github/
│   └── workflows/
│       ├── deploy-api.yml                        # API deployment
│       ├── deploy-admin.yml                      # Admin deployment
│       └── test.yml                              # Run tests
│
└── docs/
    ├── AWS-DEPLOYMENT-GUIDE.md                   # Full AWS guide (CLI)
    ├── AWS-MANUAL-DEPLOYMENT.md                  # Manual deployment (Console)
    ├── AWS-AMPLIFY-DEPLOYMENT.md                 # Amplify guide (Frontend)
    ├── GITHUB-CICD-SETUP.md                      # CI/CD setup
    ├── TROUBLESHOOTING.md                        # Issue solutions
    └── README.md                                 # This file
```

---

## 🎬 Deployment Workflow

```
┌──────────────────────────────────────────────────────┐
│  1. Initial Setup (One Time)                         │
│  ├─ Create AWS account                               │
│  ├─ Set up RDS PostgreSQL                            │
│  ├─ Set up S3 bucket                                 │
│  ├─ Deploy API to Elastic Beanstalk                  │
│  └─ Deploy Admin to Amplify                          │
│                                                       │
│  Time: 2-3 hours                                      │
│  Guide: AWS-DEPLOYMENT-GUIDE.md                       │
└──────────────────────────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────┐
│  2. CI/CD Setup (One Time)                           │
│  ├─ Add GitHub Secrets                               │
│  ├─ Verify workflows                                 │
│  └─ Test deployments                                 │
│                                                       │
│  Time: 30 minutes                                     │
│  Guide: GITHUB-CICD-SETUP.md                          │
└──────────────────────────────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────┐
│  3. Ongoing Development                              │
│  ├─ Make code changes                                │
│  ├─ Push to GitHub                                   │
│  └─ Auto-deploy happens!                             │
│                                                       │
│  Time: Automatic                                      │
│  Guide: GITHUB-CICD-SETUP.md                          │
└──────────────────────────────────────────────────────┘
```

---

## 🆘 Common Tasks

### Deploy a Change

```bash
# 1. Make your changes
vim apps/api/src/users/users.service.ts

# 2. Test locally
npm run build
npm run start:prod

# 3. Commit and push
git add .
git commit -m "feat: improve user service"
git push origin main

# 4. GitHub Actions automatically deploys!
# Watch at: https://github.com/farisaljohari/balr-academy/actions
```

### Rollback to Previous Version

```bash
# Option 1: Via EB CLI
eb deploy --version previous-version-label

# Option 2: Via AWS Console
# EB Console → Application versions → Select previous → Deploy

# Option 3: Git revert
git revert HEAD
git push origin main  # Triggers auto-deploy with reverted code
```

### Add Environment Variable

```bash
# For API (Elastic Beanstalk)
eb setenv NEW_VAR=value

# For Admin (Amplify)
# AWS Console → Amplify → Environment variables → Add
# Key: VITE_NEW_VAR, Value: value
# Amplify auto-redeploys
```

### View Logs

```bash
# API logs
eb logs
eb logs --stream  # Real-time

# Admin build logs
# Amplify Console → Your app → Latest build → View logs

# Database logs
# RDS Console → Your database → Logs & events
```

### Check Costs

```bash
# Via AWS Console
# Billing Dashboard → Cost Explorer

# Via CLI
aws ce get-cost-and-usage \
  --time-period Start=2024-01-01,End=2024-01-31 \
  --granularity MONTHLY \
  --metrics BlendedCost
```

---

## 🎓 Learning Resources

### AWS Documentation
- [Elastic Beanstalk](https://docs.aws.amazon.com/elasticbeanstalk/)
- [RDS PostgreSQL](https://docs.aws.amazon.com/rds/)
- [AWS Amplify](https://docs.amplify.aws/)
- [S3](https://docs.aws.amazon.com/s3/)

### Video Tutorials
- [AWS Elastic Beanstalk Crash Course](https://www.youtube.com/results?search_query=aws+elastic+beanstalk+tutorial)
- [AWS Amplify Tutorial](https://www.youtube.com/results?search_query=aws+amplify+tutorial)
- [GitHub Actions CI/CD](https://www.youtube.com/results?search_query=github+actions+tutorial)

### Useful Tools
- [AWS Calculator](https://calculator.aws/) - Estimate costs
- [AWS Free Tier](https://aws.amazon.com/free/) - Check limits
- [AWS Status](https://status.aws.amazon.com/) - Service status

---

## 🐛 Getting Help

### When Things Go Wrong

1. **Check the logs first**
   ```bash
   eb logs  # API logs
   ```

2. **Read the troubleshooting guide**
   - [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)

3. **Check AWS service status**
   - [https://status.aws.amazon.com/](https://status.aws.amazon.com/)

4. **Search for error message**
   - Google: "elastic beanstalk [your error]"
   - Stack Overflow
   - AWS Forums

5. **AWS Support**
   - Free tier includes basic support
   - [Create support case](https://console.aws.amazon.com/support/)

---

## 📝 Before You Start Checklist

### For Manual Deployment (Console Only):
- [ ] Read [AWS-MANUAL-DEPLOYMENT.md](./AWS-MANUAL-DEPLOYMENT.md)
- [ ] Have AWS account ready (with credit card)
- [ ] Have GitHub repository ready
- [ ] Have Node.js 20+ installed (`node --version`)
- [ ] Budget set ($50/month recommended)
- [ ] 2-3 hours of uninterrupted time

### For CLI-Based Deployment:
- [ ] Read [AWS-DEPLOYMENT-GUIDE.md](./AWS-DEPLOYMENT-GUIDE.md)
- [ ] Have AWS account ready (with credit card)
- [ ] Have GitHub repository ready
- [ ] Install AWS CLI (`aws --version`)
- [ ] Install EB CLI (`eb --version`)
- [ ] Have Node.js 20+ installed (`node --version`)
- [ ] Budget set ($50/month recommended)
- [ ] 2-3 hours of uninterrupted time

---

## 🎉 After Successful Deployment

### What You'll Have

✅ **API deployed** at `https://your-app.elasticbeanstalk.com`
✅ **Admin panel** at `https://main.xxxxx.amplifyapp.com`
✅ **PostgreSQL database** on AWS RDS
✅ **S3 bucket** for file uploads
✅ **Automated deployments** via GitHub Actions
✅ **SSL certificates** (HTTPS) included
✅ **Monitoring** via CloudWatch
✅ **Auto-scaling** capability (EB)

### Next Steps

1. Set up custom domain (optional)
2. Configure staging environment
3. Set up monitoring alerts
4. Add database backups
5. Optimize for performance
6. Add monitoring/analytics

---

## 📧 Questions?

If you have questions about this documentation:

1. Check [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
2. Review [AWS-DEPLOYMENT-GUIDE.md](./AWS-DEPLOYMENT-GUIDE.md)
3. Search AWS documentation
4. Ask in AWS community forums

---

**Good luck with your deployment! 🚀**

Remember: The first deployment is always the hardest. After that, everything is automated!
