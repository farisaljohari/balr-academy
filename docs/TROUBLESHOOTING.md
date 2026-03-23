# AWS Deployment Troubleshooting Guide

Common issues and solutions for BALR application deployment on AWS.

## 📋 Table of Contents

1. [API Issues (Elastic Beanstalk)](#api-issues)
2. [Admin Panel Issues (Amplify)](#admin-panel-issues)
3. [Database Issues (RDS)](#database-issues)
4. [S3 Upload Issues](#s3-upload-issues)
5. [GitHub Actions Issues](#github-actions-issues)
6. [General AWS Issues](#general-aws-issues)
7. [Performance Issues](#performance-issues)
8. [Security & Access Issues](#security--access-issues)

---

## API Issues (Elastic Beanstalk)

### 🔴 Issue: API Returns 502 Bad Gateway

**Symptoms:**
- API URL loads but returns 502 error
- Health status shows "Severe" or "Degraded"

**Causes & Solutions:**

**1. Application Not Starting**

```bash
# Check application logs
eb logs

# Look for errors like:
# - "npm: command not found"
# - "Error: Cannot find module"
# - "Port already in use"
```

**Solution:**
```bash
# Verify your Procfile
cat apps/api/Procfile
# Should contain: web: npm run start:prod

# Check if build was successful
eb logs | grep "npm run build"

# Manually SSH and check
eb ssh
cd /var/app/current
npm run start:prod  # See if it starts
```

**2. Wrong Port Configuration**

```bash
# EB expects application on port 8080 internally
# But your app uses PORT env variable

# Check environment variables
eb printenv

# Ensure PORT is NOT set, or set to 8080
# Your code should use: process.env.PORT || 3000

# In main.ts, you should have:
# await app.listen(process.env.PORT || 3000);
```

**Solution:**
```bash
# Remove PORT env var if set incorrectly
eb setenv PORT=8080

# Or ensure your code listens on process.env.PORT
```

**3. Missing Dependencies**

```bash
# Check if all dependencies are installed
eb ssh
cd /var/app/current
ls node_modules/  # Should have all packages
```

**Solution:**
```bash
# Ensure package.json includes all dependencies
# Rebuild and redeploy
cd apps/api
npm install
npm run build
eb deploy
```

---

### 🔴 Issue: API Crashes After Deployment

**Symptoms:**
- Deployment succeeds but API crashes
- Health goes from Green → Yellow → Red
- Logs show uncaught exceptions

**Diagnosis:**
```bash
# View real-time logs
eb logs --stream

# Common errors:
# 1. Database connection timeout
# 2. Missing environment variables
# 3. Uncaught promise rejections
# 4. TypeORM initialization errors
```

**Solutions:**

**1. Database Connection Issues**
```bash
# Test database connectivity
eb ssh
ping your-rds-endpoint.rds.amazonaws.com

# If ping fails, check security group:
# RDS Security Group should allow inbound from EB security group

# Get EB security group ID
aws ec2 describe-instances \
  --filters "Name=tag:elasticbeanstalk:environment-name,Values=balr-api-production" \
  --query 'Reservations[*].Instances[*].SecurityGroups[*].GroupId'

# Add this to RDS security group inbound rules
```

**2. Missing Environment Variables**
```bash
# List all environment variables
eb printenv

# Compare with your .env.example
# Add any missing ones:
eb setenv KEY=value
```

**3. Memory Issues**
```bash
# If instance runs out of memory
# Upgrade instance type:
eb scale 1 -i t3.small  # Upgrade from t3.micro
```

---

### 🔴 Issue: Changes Not Reflecting After Deployment

**Symptoms:**
- Deployed new code but API still serves old version
- Logs show old code running

**Solutions:**

**1. Force Clean Deployment**
```bash
cd apps/api

# Clean everything
rm -rf dist node_modules

# Reinstall and rebuild
npm install
npm run build

# Create fresh deployment package
zip -r ../deploy.zip . -x "node_modules/*" ".git/*"

# Deploy
eb deploy --staged
```

**2. Clear Application Cache**
```bash
# SSH into instance
eb ssh

# Restart application
sudo systemctl restart web

# Or restart entire environment
exit
eb restart
```

**3. Check Version Label**
```bash
# Verify which version is deployed
eb status

# Check application versions
aws elasticbeanstalk describe-application-versions \
  --application-name balr-api \
  --query 'ApplicationVersions[*].[VersionLabel,DateCreated]' \
  --output table
```

---

### 🔴 Issue: Deployment Times Out

**Symptoms:**
- Deployment hangs for 30+ minutes
- Eventually fails with timeout error

**Solutions:**

**1. Increase Deployment Timeout**
```bash
# Edit .ebextensions/environment.config
# Add:
option_settings:
  aws:elasticbeanstalk:command:
    DeploymentPolicy: Rolling
    Timeout: 600  # 10 minutes

# Redeploy
eb deploy
```

**2. Check Build Time**
```bash
# Build might be slow
# Test locally:
time npm run build

# If slow, optimize:
# - Remove unused dependencies
# - Use npm ci instead of npm install
# - Enable build caching
```

**3. Split Deployment Steps**
```bash
# Instead of building on EB, build locally:
npm run build

# Commit dist folder temporarily
git add dist/ -f
git commit -m "Add built files"

# Update Procfile to skip build:
web: node dist/main.js

eb deploy
```

---

## Admin Panel Issues (Amplify)

### 🔴 Issue: Build Fails in Amplify

**Symptoms:**
- Amplify shows "Build failed"
- Error in build logs

**Common Errors & Solutions:**

**1. "Cannot find module" Error**
```bash
# Error: Cannot find module '@vitejs/plugin-react'

# Solution: Ensure all dependencies are in package.json
cd apps/admin
npm install --save-dev @vitejs/plugin-react
git add package.json package-lock.json
git commit -m "fix: add missing dependencies"
git push
```

**2. "amplify.yml not found"**
```bash
# Amplify can't find configuration

# Solution: Verify amplify.yml location
ls apps/admin/amplify.yml  # Should exist

# In Amplify Console:
# App settings → Build settings
# Build specification: apps/admin/amplify.yml
```

**3. Build Exceeds Time Limit**
```bash
# Build times out after 15 minutes

# Solution 1: Optimize dependencies
npm install --production

# Solution 2: Use npm ci instead of npm install
# Edit amplify.yml:
preBuild:
  commands:
    - cd apps/admin
    - npm ci  # Faster than npm install

# Solution 3: Enable caching
# Already in amplify.yml:
cache:
  paths:
    - apps/admin/node_modules/**/*
```

**4. "VITE_API_URL is undefined"**
```bash
# API URL not set

# Solution:
# Amplify Console → Environment variables
# Add: VITE_API_URL = https://your-api-url
# Trigger redeploy
```

---

### 🔴 Issue: Admin Panel Shows White Screen

**Symptoms:**
- Admin panel loads but shows blank white screen
- Console shows errors

**Solutions:**

**1. Check Browser Console**
```javascript
// Open browser console (F12)
// Common errors:

// Error: "Failed to fetch"
// → API is down or CORS issue

// Error: "Cannot read property 'xxx' of undefined"
// → JavaScript error in code

// Error: "net::ERR_NAME_NOT_RESOLVED"
// → DNS issue or wrong API URL
```

**2. Verify API URL**
```bash
# Check environment variable in Amplify
# Should be: https://your-api.elasticbeanstalk.com
# NOT: http://localhost:3000

# Test API manually:
curl https://your-api.elasticbeanstalk.com/

# Should return response, not error
```

**3. CORS Issues**
```bash
# If browser console shows CORS error:
# "Access to fetch at '...' has been blocked by CORS policy"

# Solution: Update API CORS settings
eb ssh
# OR set via environment variable:
eb setenv CORS_ORIGINS=https://main.xxxxx.amplifyapp.com

# In your NestJS main.ts, ensure:
# app.enableCors({
#   origin: process.env.CORS_ORIGINS?.split(',') || '*'
# });
```

---

### 🔴 Issue: Admin Panel Not Auto-Deploying

**Symptoms:**
- Push to GitHub but Amplify doesn't build
- No new build appears in Amplify console

**Solutions:**

**1. Check Webhook**
```
Amplify Console → Your app → App settings → General

Webhook URL should be present
If missing:
- General → Edit
- Save (this recreates webhook)
```

**2. Check Branch Connection**
```
Amplify Console → Your app → App settings → General

Connected branch: main
Repository: farisaljohari/balr-academy

If disconnected:
- App settings → General → Edit
- Reconnect GitHub repository
```

**3. Manually Trigger Build**
```
Amplify Console → Your app
Click "Redeploy this version"

Or use AWS CLI:
aws amplify start-job \
  --app-id xxxxx \
  --branch-name main \
  --job-type RELEASE
```

---

## Database Issues (RDS)

### 🔴 Issue: Cannot Connect to Database

**Symptoms:**
- API logs show "Connection timeout" or "Connection refused"
- TypeORM initialization fails

**Solutions:**

**1. Check Security Group**
```bash
# RDS must allow connections from:
# - Your IP (for local testing)
# - EB security group (for API)

# Get your IP
curl https://checkip.amazonaws.com

# AWS Console → RDS → Your DB → Security group
# Inbound rules should have:
# Type: PostgreSQL, Port: 5432, Source: Your IP
# Type: PostgreSQL, Port: 5432, Source: EB-security-group-id
```

**2. Verify Connection String**
```bash
# Test connection manually
eb ssh

# Install psql (if not available)
sudo yum install postgresql15 -y

# Test connection
psql -h your-rds-endpoint.rds.amazonaws.com \
     -U postgres \
     -d balr_db

# If connection fails:
# - Check hostname (should be RDS endpoint)
# - Check username/password
# - Check database name
```

**3. Check Environment Variables**
```bash
# Ensure all DB env vars are set
eb printenv | grep DB

# Should show:
# DB_HOST=your-rds-endpoint.rds.amazonaws.com
# DB_PORT=5432
# DB_USERNAME=postgres
# DB_PASSWORD=xxxxx
# DB_DATABASE=balr_db

# If any missing:
eb setenv DB_HOST=your-value DB_PORT=5432 ...
```

---

### 🔴 Issue: Database Performance Slow

**Symptoms:**
- API responses take 5+ seconds
- Database CPU at 100%
- Too many connections

**Solutions:**

**1. Check Connection Pool**
```typescript
// In your TypeORM config:
{
  type: 'postgres',
  // ...
  extra: {
    max: 10,        // Maximum connections
    min: 2,         // Minimum connections
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 2000,
  }
}
```

**2. Add Database Indexes**
```sql
-- Check slow queries
SELECT * FROM pg_stat_statements
ORDER BY mean_exec_time DESC
LIMIT 10;

-- Add indexes on frequently queried columns
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_drills_category ON drills(category);
```

**3. Upgrade Instance**
```bash
# If consistently slow, upgrade instance
# AWS Console → RDS → Your DB → Modify
# Change instance class: db.t3.small (more CPU/RAM)
```

---

### 🔴 Issue: Database Storage Full

**Symptoms:**
- Error: "No space left on device"
- Cannot insert new records

**Solutions:**

```bash
# Check storage usage
# AWS Console → RDS → Your DB → Monitoring
# Look for "Free Storage Space"

# Immediate fix:
# 1. Delete old logs/backups
# 2. Increase storage:
#    RDS Console → Modify → Allocated storage: 40GB

# Long-term fix:
# Enable storage autoscaling:
# RDS Console → Modify → Storage autoscaling: Enable
```

---

## S3 Upload Issues

### 🔴 Issue: File Upload Fails

**Symptoms:**
- API returns 403 Forbidden
- S3 upload times out

**Solutions:**

**1. Check IAM Permissions**
```bash
# Verify IAM user has S3 access
aws s3 ls s3://your-bucket-name/

# If access denied:
# IAM Console → Users → balr-s3-user
# Ensure AmazonS3FullAccess policy is attached
```

**2. Check Bucket Policy**
```json
// S3 Console → Your bucket → Permissions → Bucket policy
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-bucket-name/*"
    }
  ]
}
```

**3. Check CORS Configuration**
```json
// S3 Console → Your bucket → Permissions → CORS
[
  {
    "AllowedHeaders": ["*"],
    "AllowedMethods": ["GET", "PUT", "POST", "DELETE"],
    "AllowedOrigins": ["*"],
    "ExposeHeaders": ["ETag"]
  }
]
```

---

## GitHub Actions Issues

### 🔴 Issue: Workflow Not Triggering

**Symptoms:**
- Push to GitHub but workflow doesn't run
- No workflow appears in Actions tab

**Solutions:**

**1. Check Path Filters**
```yaml
# Workflow only runs if these paths change:
on:
  push:
    paths:
      - 'apps/api/**'

# Verify your changes are in correct path:
git diff --name-only HEAD~1

# If you changed apps/admin, only admin workflow runs
```

**2. Check Branch**
```yaml
# Workflow only runs on specific branches:
on:
  push:
    branches:
      - main

# Check your current branch:
git branch

# If on feature branch, workflow won't run
# Only runs on 'main' branch
```

**3. Manually Trigger**
```
GitHub → Actions → Select workflow
Click "Run workflow"
Select branch: main
Click "Run workflow"
```

---

### 🔴 Issue: Workflow Fails with "Access Denied"

**Symptoms:**
- Workflow runs but fails at deployment step
- Error: "InvalidAccessKeyId" or "UnauthorizedOperation"

**Solutions:**

**1. Verify GitHub Secrets**
```
GitHub → Settings → Secrets and variables → Actions

Ensure these exist:
✅ AWS_ACCESS_KEY_ID
✅ AWS_SECRET_ACCESS_KEY
✅ AWS_REGION
✅ EB_APPLICATION_NAME
✅ EB_ENVIRONMENT_NAME

# Test credentials locally:
export AWS_ACCESS_KEY_ID="your_key"
export AWS_SECRET_ACCESS_KEY="your_secret"
aws sts get-caller-identity

# If this fails, credentials are invalid
```

**2. Rotate AWS Keys**
```bash
# Create new access key
aws iam create-access-key --user-name balr-deployer

# Update GitHub secrets with new keys

# Delete old key
aws iam delete-access-key --user-name balr-deployer --access-key-id OLD_KEY_ID
```

---

## General AWS Issues

### 🔴 Issue: Billed More Than Expected

**Symptoms:**
- AWS bill higher than expected
- Free tier exceeded

**Solutions:**

**1. Check Cost Explorer**
```
AWS Console → Cost Management → Cost Explorer

See breakdown of costs by service

Common expensive services:
- RDS (if not t3.micro)
- Data transfer
- Load balancer
```

**2. Review Free Tier Usage**
```
AWS Console → Billing → Free Tier

Shows:
- How much free tier used
- When you'll exceed limits
- Current month charges
```

**3. Stop Unused Resources**
```bash
# List all running instances
aws ec2 describe-instances --query 'Reservations[*].Instances[*].[InstanceId,State.Name,InstanceType]'

# Stop EB environment when not in use
eb terminate balr-api-staging  # Stop staging

# Delete unused S3 objects
aws s3 rm s3://your-bucket/old-files --recursive

# Take RDS snapshot and delete database (if not needed)
aws rds create-db-snapshot --db-instance-identifier balr-db --db-snapshot-identifier balr-backup
aws rds delete-db-instance --db-instance-identifier balr-db
```

---

## Performance Issues

### 🔴 Issue: API Slow Response Times

**Solutions:**

**1. Enable Caching**
```typescript
// Install cache manager
npm install cache-manager

// In your NestJS service:
@Injectable()
export class UsersService {
  @Cacheable('users', { ttl: 300 })  // Cache for 5 minutes
  async findAll() {
    return this.usersRepository.find();
  }
}
```

**2. Add Database Indexes**
```sql
-- Index frequently queried columns
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_created_at ON users(created_at);
```

**3. Optimize Queries**
```typescript
// Use select to fetch only needed fields
const users = await this.usersRepository.find({
  select: ['id', 'email', 'name'],  // Don't fetch everything
});

// Use pagination
const users = await this.usersRepository.find({
  take: 20,
  skip: 0,
});
```

---

## Security & Access Issues

### 🔴 Issue: Someone Unauthorized Accessed AWS

**Immediate Actions:**

```bash
# 1. Rotate ALL credentials immediately
aws iam update-access-key --access-key-id KEY --status Inactive --user-name balr-deployer

# 2. Check CloudTrail for suspicious activity
aws cloudtrail lookup-events --max-results 50

# 3. Change root password
# AWS Console → My Account → Security Credentials

# 4. Enable MFA if not already
# AWS Console → IAM → Users → Your user → Security credentials → MFA

# 5. Review IAM policies
# Remove overly permissive policies

# 6. Check for unauthorized resources
aws ec2 describe-instances  # Look for unknown instances
aws s3 ls  # Look for unknown buckets
```

---

## Getting Additional Help

### AWS Support

```
AWS Console → Support → Create case

Free support includes:
- Account and billing questions
- Service limit increases

Paid support ($29+/month):
- Technical support
- 24/7 access
- Response within hours
```

### EB CLI Troubleshooting

```bash
# Verbose output for debugging
eb deploy --verbose

# Check environment health details
eb health --view-request 1234567890

# Download full logs
eb logs --all
```

### Enable Debug Mode

```bash
# Set environment to debug
eb setenv NODE_ENV=development LOG_LEVEL=debug

# View real-time logs
eb logs --stream

# Don't forget to set back to production!
eb setenv NODE_ENV=production LOG_LEVEL=info
```

---

## Emergency Contacts

- **AWS Support:** [https://console.aws.amazon.com/support/](https://console.aws.amazon.com/support/)
- **AWS Status:** [https://status.aws.amazon.com/](https://status.aws.amazon.com/)
- **GitHub Status:** [https://www.githubstatus.com/](https://www.githubstatus.com/)

---

## 📚 Related Documentation

- [AWS Deployment Guide](./AWS-DEPLOYMENT-GUIDE.md)
- [GitHub CI/CD Setup](./GITHUB-CICD-SETUP.md)
- [AWS Elastic Beanstalk Docs](https://docs.aws.amazon.com/elasticbeanstalk/)
- [AWS Amplify Docs](https://docs.amplify.aws/)
