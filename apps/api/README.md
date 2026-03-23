# Backend

## Overview
This is the backend API for the BALR Soccer Academy application, built using NestJS. It provides endpoints for managing users, training drills, categories, notifications, and admin functionality.

## Database Model
The database uses PostgreSQL and TypeORM.

The main entities are:

User - Stores user account information
Category - Training drill categories
Drill - Soccer training drills with video content
Session - User authentication sessions
Other Entities - OTPs, notifications, user activity, etc.

## Architecture
The application is deployed on AWS using S3 for file storage with CloudFront CDN for content delivery. There are separate environments for development, staging, and production.


## Installation
First, ensure that you have Node.js `v20.11` or newer (LTS ONLY) installed on your system.

To install the project dependencies, run the following command in the project root directory:

```bash
$ npm install
```

## Running the app

```bash
# development
$ npm run start

# watch mode
$ npm run start:dev

# production mode
$ npm run start:prod
```

## Test

```bash
# unit tests
$ npm run test

# e2e tests
$ npm run test:e2e

# test coverage
$ npm run test:cov
```

## Architecture
                                       +----------------------------------+
                                       |                                  |
                                       |         Applications             |
                                       |                                  |
         +-----------------------------+-------------+--------------------+
         |                                             |                   |
         |                                             | API Calls         |
         |                                             |                   |
         |                                             v                   |
         |            +---------------------+------------------------+     |
         |            |                     |                        |     |
         |            |     Dev Slot        |     Staging Slot       |     |
         |            |                     |                        |     |
         |            +---------------------+------------------------+     |
         |                     |                          |                |
         |                     |                          |                |
         |                     |                          |                |
         |            +------------------+       +---------------------+     |
         |            |  Dev Database    |       |  Staging Database   |     |
         |            +------------------+       +---------------------+     |
         |                                                                 |
         |              +-----------------------------------------+        |
         |              |                                         |        |
         |              |                Production               |        |
         |              |                                         |        |
         |              +-----------------------------------------+        |
         |                     |                          |                |
         |                     |                          |                |
         |                     |                          |                |
         |            +------------------+                |                |
         |            | Production DB    |                |                |
         |            | Highly Available |                |                |
         |            |     Cluster      |                |                |
         |            +------------------+----------------+                |
         |            |  Production DB   |                |                |
         |            |  Standby Node    |                |                |
         |            +------------------+                |                |
         |            |  Production DB   |                |                |
         |            |  Standby Node    |                |                |
         |            +------------------+                |                |
         |            |  Production DB   |                |                |
         |            |  Standby Node    |                |                |
         |            +------------------+----------------+                |
         +-----------------------------------------------------------------+
