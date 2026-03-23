# GitHub Actions CI/CD Setup Guide

Complete guide to set up automated deployments for your monorepo using GitHub Actions.

## 📋 Table of Contents

1. [Overview](#overview)
2. [How It Works](#how-it-works)
3. [Prerequisites](#prerequisites)
4. [GitHub Secrets Setup](#github-secrets-setup)
5. [Workflow Configuration](#workflow-configuration)
6. [Testing the Workflows](#testing-the-workflows)
7. [Deployment Scenarios](#deployment-scenarios)
8. [Monitoring Deployments](#monitoring-deployments)
9. [Advanced Configuration](#advanced-configuration)

---

## Overview

Your project now includes automated CI/CD pipelines that:

✅ **Detect changes** in specific monorepo folders (apps/api or apps/admin)
✅ **Deploy only what changed** (saves time and resources)
✅ **Run tests** before deployment (optional)
✅ **Notify on success/failure**
✅ **Support manual triggers** for emergency deployments

### Workflow Files Created

```
.github/workflows/
├── deploy-api.yml      # Deploys API to Elastic Beanstalk
├── deploy-admin.yml    # Notifies Amplify auto-deployment
└── test.yml           # Runs tests on pull requests
```

---

## How It Works

### Monorepo Smart Deployment

```
┌─────────────────────────────────────────────┐
│  You push changes to GitHub (main branch)   │
└──────────────────┬──────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────┐
│        GitHub Actions Detects Changes        │
│  (Uses path filters to check what changed)  │
└─────┬──────────────────────────────┬────────┘
      │                              │
      │ apps/api/** changed?         │ apps/admin/** changed?
      │                              │
      ▼ YES                          ▼ YES
┌──────────────────┐          ┌──────────────────┐
│ deploy-api.yml   │          │ deploy-admin.yml │
│ workflow runs    │          │ workflow runs    │
└─────┬────────────┘          └─────┬────────────┘
      │                              │
      ▼                              ▼
┌──────────────────┐          ┌──────────────────┐
│ Elastic Beanstalk│          │ AWS Amplify      │
│ (API deployed)   │          │ (Auto-deploys)   │
└──────────────────┘          └──────────────────┘
```

### Example Scenarios

**Scenario 1:** You edit `apps/api/src/users/users.service.ts`
- ✅ `deploy-api.yml` runs → Deploys API
- ❌ `deploy-admin.yml` does NOT run

**Scenario 2:** You edit `apps/admin/src/pages/Dashboard.tsx`
- ❌ `deploy-api.yml` does NOT run
- ✅ `deploy-admin.yml` runs → Amplify deploys Admin

**Scenario 3:** You edit both API and Admin files
- ✅ Both workflows run
- ✅ Both deployments happen in parallel

---

## Prerequisites

Before setting up CI/CD, ensure:

1. ✅ AWS account is configured
2. ✅ Elastic Beanstalk application is deployed
3. ✅ Amplify is connected to GitHub
4. ✅ IAM user has necessary permissions
5. ✅ GitHub repository is accessible

---

## GitHub Secrets Setup

GitHub Secrets store sensitive credentials securely. They're never exposed in logs or code.

### Step 1: Navigate to Repository Settings

```
1. Go to your GitHub repository
2. Click "Settings" tab
3. In left sidebar, click "Secrets and variables" → "Actions"
4. Click "New repository secret"
```

### Step 2: Add Required Secrets

Add these secrets one by one:

#### AWS Credentials

```
Secret Name: AWS_ACCESS_KEY_ID
Value: Your IAM user's Access Key ID

Secret Name: AWS_SECRET_ACCESS_KEY
Value: Your IAM user's Secret Access Key
```

**How to get these:**
```bash
# If you lost them, create new access keys:
aws iam create-access-key --user-name balr-deployer
```

#### AWS Region

```
Secret Name: AWS_REGION
Value: us-east-1  (or your region)
```

#### Elastic Beanstalk Application

```
Secret Name: EB_APPLICATION_NAME
Value: balr-api

Secret Name: EB_ENVIRONMENT_NAME
Value: balr-api-production
```

**How to verify these:**
```bash
# List your EB applications
eb list

# Check application name
eb status
```

#### Admin Panel API URL (Optional)

```
Secret Name: VITE_API_URL
Value: https://your-api-url.elasticbeanstalk.com

(This is already set in Amplify, but good to have for testing)
```

### Step 3: Verify Secrets

After adding all secrets, you should see:

```
Repository secrets (6)

AWS_ACCESS_KEY_ID
AWS_SECRET_ACCESS_KEY
AWS_REGION
EB_APPLICATION_NAME
EB_ENVIRONMENT_NAME
VITE_API_URL
```

### Security Best Practices

⚠️ **IMPORTANT:**

1. **Never** commit secrets to code
2. **Rotate** access keys every 90 days
3. **Use** least privilege IAM policies
4. **Enable** MFA on AWS root account
5. **Monitor** CloudTrail for suspicious activity

---

## Workflow Configuration

The workflows are already configured in `.github/workflows/`, but here's what they do:

### 1. API Deployment Workflow (`deploy-api.yml`)

**Triggers:**
- Push to `main` branch
- Only when files in `apps/api/**` change
- Manual trigger available

**What it does:**
1. Checks out code
2. Sets up Node.js 20
3. Installs dependencies
4. Builds the application
5. Runs tests (optional)
6. Creates deployment package (zip)
7. Deploys to Elastic Beanstalk
8. Waits for deployment to complete

**Key Features:**
```yaml
# Path filtering - only run when API changes
paths:
  - 'apps/api/**'
  - '.github/workflows/deploy-api.yml'
  - '!apps/api/README.md'  # Ignore README changes

# Working directory set to apps/api
defaults:
  run:
    working-directory: apps/api

# Version labeling
version_label: "api-20241015_143022-abc123"
```

### 2. Admin Deployment Workflow (`deploy-admin.yml`)

**Triggers:**
- Push to `main` branch
- Only when files in `apps/admin/**` change
- Manual trigger available

**What it does:**
1. Checks out code
2. Runs lint checks
3. Verifies build works
4. Notifies that Amplify will auto-deploy

**Why it doesn't deploy directly:**
- Amplify is already connected to GitHub
- Amplify automatically deploys when it detects changes
- This workflow validates the build before Amplify deploys

### 3. Test Workflow (`test.yml`)

**Triggers:**
- Pull requests to `main` or `develop`

**What it does:**
- Runs tests for changed apps
- Ensures code quality before merge
- Prevents broken code from reaching production

---

## Testing the Workflows

### Test 1: API Deployment

```bash
# 1. Make a change to API
echo "// test deployment" >> apps/api/src/main.ts

# 2. Commit and push
git add apps/api/src/main.ts
git commit -m "test: trigger API deployment"
git push origin main

# 3. Watch the workflow
# Go to: https://github.com/farisaljohari/balr-academy/actions

# You should see:
# ✅ Deploy API to AWS Elastic Beanstalk - Running
# (deploy-admin.yml will NOT run)
```

### Test 2: Admin Deployment

```bash
# 1. Make a change to Admin
echo "// test deployment" >> apps/admin/src/App.tsx

# 2. Commit and push
git add apps/admin/src/App.tsx
git commit -m "test: trigger Admin deployment"
git push origin main

# 3. Watch the workflow
# Go to: https://github.com/farisaljohari/balr-academy/actions

# You should see:
# ✅ Deploy Admin to AWS Amplify - Running
# (deploy-api.yml will NOT run)

# 4. Check Amplify
# Go to: https://console.aws.amazon.com/amplify/
# You'll see a new build starting
```

### Test 3: Both Deployments

```bash
# 1. Make changes to both
echo "// test" >> apps/api/src/main.ts
echo "// test" >> apps/admin/src/App.tsx

# 2. Commit and push
git add apps/api/ apps/admin/
git commit -m "feat: update both API and Admin"
git push origin main

# 3. Watch both workflows run in parallel
# Go to: https://github.com/farisaljohari/balr-academy/actions

# You should see:
# ✅ Deploy API to AWS Elastic Beanstalk - Running
# ✅ Deploy Admin to AWS Amplify - Running
```

### Test 4: Manual Trigger

Sometimes you need to redeploy without code changes:

```
1. Go to: https://github.com/farisaljohari/balr-academy/actions
2. Click on "Deploy API to AWS Elastic Beanstalk" (left sidebar)
3. Click "Run workflow" button (right side)
4. Select branch: main
5. Click "Run workflow"
```

---

## Deployment Scenarios

### Scenario 1: Hot Fix Deployment

```bash
# Critical bug in production API

# 1. Create hotfix branch
git checkout -b hotfix/critical-bug

# 2. Fix the bug
# ... make changes ...

# 3. Test locally
npm run build
npm test

# 4. Merge to main (will trigger deployment)
git checkout main
git merge hotfix/critical-bug
git push origin main

# Deployment starts automatically!
```

### Scenario 2: Feature Branch (No Deployment)

```bash
# Working on new feature - don't deploy yet

# 1. Create feature branch
git checkout -b feature/new-dashboard

# 2. Make changes
# ... work on feature ...

# 3. Push to feature branch
git push origin feature/new-dashboard

# ✅ No deployment happens!
# Only pull request tests run (test.yml)

# 4. When ready, merge to main
# Create Pull Request → Merge → Auto-deploy
```

### Scenario 3: Rollback

```bash
# Deployment broke something - rollback!

# Option 1: Revert commit
git revert HEAD
git push origin main
# This triggers new deployment with previous code

# Option 2: Elastic Beanstalk Console
# 1. Go to EB Console
# 2. Click "Application versions"
# 3. Select previous version
# 4. Click "Deploy"

# Option 3: EB CLI
eb deploy --version previous-version-label
```

---

## Monitoring Deployments

### GitHub Actions Dashboard

```
https://github.com/farisaljohari/balr-academy/actions

Here you can:
✅ See all workflow runs
✅ Check deployment status
✅ View detailed logs
✅ Re-run failed deployments
✅ Download artifacts
```

### Elastic Beanstalk Monitoring

```bash
# Check environment health
eb health

# View recent logs
eb logs

# Monitor in real-time
eb logs --stream
```

### AWS Console Monitoring

**Elastic Beanstalk:**
```
https://console.aws.amazon.com/elasticbeanstalk/

Dashboard shows:
- Environment health
- Recent deployments
- Error logs
- Monitoring graphs
```

**Amplify:**
```
https://console.aws.amazon.com/amplify/

Shows:
- Build history
- Deployment status
- Preview URLs
- Error logs
```

**CloudWatch:**
```
https://console.aws.amazon.com/cloudwatch/

Set up alarms for:
- Deployment failures
- High error rates
- Performance issues
```

---

## Advanced Configuration

### 1. Add Slack Notifications

```yaml
# Add to deploy-api.yml after deployment step

- name: Notify Slack on Success
  if: success()
  uses: slackapi/slack-github-action@v1
  with:
    payload: |
      {
        "text": "✅ API deployed successfully to production!"
      }
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}

- name: Notify Slack on Failure
  if: failure()
  uses: slackapi/slack-github-action@v1
  with:
    payload: |
      {
        "text": "❌ API deployment failed! Check GitHub Actions."
      }
  env:
    SLACK_WEBHOOK_URL: ${{ secrets.SLACK_WEBHOOK_URL }}
```

### 2. Add Staging Environment

```yaml
# Create .github/workflows/deploy-api-staging.yml

on:
  push:
    branches:
      - develop  # Deploy to staging on develop branch
    paths:
      - 'apps/api/**'

# Same steps as production, but use:
environment_name: balr-api-staging
```

### 3. Add Database Migrations

```yaml
# Add to deploy-api.yml before deployment

- name: Run Database Migrations
  run: |
    npm run migration:run
  env:
    DB_HOST: ${{ secrets.DB_HOST }}
    DB_PASSWORD: ${{ secrets.DB_PASSWORD }}
    # ... other DB env vars
```

### 4. Add E2E Tests

```yaml
# Add to deploy-api.yml after deployment

- name: Run E2E Tests
  run: |
    npm run test:e2e
  env:
    API_URL: ${{ secrets.API_URL }}
```

### 5. Conditional Deployments

```yaml
# Only deploy during business hours (UTC)

- name: Check time
  id: check-time
  run: |
    hour=$(date +%H)
    if [ $hour -ge 9 ] && [ $hour -le 17 ]; then
      echo "deploy=true" >> $GITHUB_OUTPUT
    else
      echo "deploy=false" >> $GITHUB_OUTPUT
      echo "⏰ Outside deployment window (9 AM - 5 PM UTC)"
    fi

- name: Deploy
  if: steps.check-time.outputs.deploy == 'true'
  # ... deployment steps
```

---

## Troubleshooting CI/CD

### Issue: Workflow Not Triggering

**Cause:** Path filter not matching

**Solution:**
```bash
# Check what paths changed
git diff --name-only HEAD~1

# Ensure changes are in apps/api/** or apps/admin/**

# Force trigger manually:
# Go to Actions → Select workflow → Run workflow
```

### Issue: Deployment Fails with "Access Denied"

**Cause:** AWS credentials invalid or insufficient permissions

**Solution:**
```bash
# Verify credentials
aws sts get-caller-identity

# Check IAM permissions
aws iam get-user --user-name balr-deployer

# Rotate keys if needed
aws iam create-access-key --user-name balr-deployer

# Update GitHub secrets with new keys
```

### Issue: Build Succeeds but Deployment Fails

**Cause:** Elastic Beanstalk environment issue

**Solution:**
```bash
# Check EB environment health
eb health

# View detailed logs
eb logs

# Common fixes:
# 1. Environment variables missing
# 2. Database connection failed
# 3. Port configuration wrong
```

### Issue: Amplify Not Auto-Deploying

**Cause:** Amplify not detecting changes

**Solution:**
```
1. Go to Amplify Console
2. App settings → Build settings
3. Verify monorepo configuration in amplify.yml
4. Check if webhook is connected:
   App settings → General → App details → Webhook

5. Manually trigger build:
   Click "Redeploy this version"
```

---

## Best Practices

### 1. Branch Protection

```
Settings → Branches → Add rule

Branch name pattern: main

☑ Require pull request reviews before merging
☑ Require status checks to pass before merging
☑ Require branches to be up to date before merging

Status checks:
☑ Test API
☑ Test Admin
```

### 2. Environment Separation

```
main → production
develop → staging
feature/* → no deployment (tests only)
```

### 3. Deployment Schedule

```
Production deployments:
- Monday to Thursday
- 9 AM - 5 PM (business hours)
- Never on Friday (weekend risk!)
```

### 4. Rollback Plan

```
Always have a rollback plan:
1. Keep last 3 working versions
2. Test in staging first
3. Deploy during low traffic
4. Monitor for 1 hour post-deployment
```

---

## 🎉 CI/CD Setup Complete!

Your automated deployment pipeline is now ready!

**What happens now:**

1. ✅ Code changes trigger automatic deployments
2. ✅ Only affected apps are deployed (saves time)
3. ✅ Tests run before deployment (catches bugs)
4. ✅ Full deployment history in GitHub Actions
5. ✅ Easy rollback if something breaks

### Next Steps:

- Monitor your first few deployments closely
- Set up Slack/email notifications
- Configure staging environment
- Add more comprehensive tests

---

## 📚 Related Documentation

- [AWS Deployment Guide](./AWS-DEPLOYMENT-GUIDE.md) - Initial AWS setup
- [Troubleshooting Guide](./TROUBLESHOOTING.md) - Common issues and fixes
- [GitHub Actions Docs](https://docs.github.com/en/actions) - Official documentation

---

## 🆘 Need Help?

If you encounter issues:

1. Check [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
2. View workflow logs in GitHub Actions
3. Check AWS CloudWatch logs
4. Review EB environment health

**Support Resources:**
- GitHub Actions: [https://github.com/features/actions](https://github.com/features/actions)
- EB Deployment: [https://docs.aws.amazon.com/elasticbeanstalk/](https://docs.aws.amazon.com/elasticbeanstalk/)
- Amplify: [https://docs.amplify.aws/](https://docs.amplify.aws/)
