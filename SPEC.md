# Employee Lifecycle Management (ELM) Service Specification

## 1. Project Overview

**Project Name:** Employee Lifecycle Management (ELM) Service  
**Project Type:** Web Application (SaaS)  
**Core Functionality:** HR lifecycle management covering employee journey from pre-onboarding to offboarding  
**Target Users:** HR administrators, employees, managers

---

## 2. Technology Stack

- **Frontend:** Next.js 14 (App Router), TypeScript, Tailwind CSS
- **Backend:** Next.js API Routes (Server Actions)
- **Database:** PostgreSQL with Prisma ORM
- **Authentication:** NextAuth.js with Email/Password + Temporary Password
- **Document Signing:** Digital signature (simulated)
- **File Storage:** Local storage / Docker volume
- **Container:** Docker + Docker Compose

---

## 3. Employee Lifecycle Stages

### 3.1 Pre-onboarding (입사 전)
- **Status:** `PENDING` → `PRE_APPROVED`
- **Trigger:** HR creates employee record with personal email
- **Features:**
  - Personal information collection (이름, 생년월일, 주소, 연락처)
  - Emergency contact registration
  - Bank account information
  - Document upload (신분증, 학력증명서, 경력증명서)
  - Background check consent
  - Offer letter acknowledgment

### 3.2 Onboarding (입사 시점)
- **Status:** `PRE_APPROVED` → `ONBOARDING` → `ACTIVE`
- **Trigger:** Employee logs in with company email for the first time
- **Features:**
  - Splash screen (최초 로그인 화면)
  - Temporary password login (임시 비밀번호로 로그인)
  - Force password change on first login
  - Profile completion (사진, 부서, 직책)
  - 건강검진 진행 체크 (Health check tracking)
  - 계정 및 장비 신청 폼 (IT equipment request)
  - Mandatory training modules
  - 근로계약서/관련 서약 및 동의서 전자서명
  - HR approval triggers SSO, 그룹웨어, 시스템 계정 자동 연동

### 3.3 Active Employment (입사 후)
- **Status:** `ACTIVE`
- **Features:**
  - Performance evaluations (정기 평가)
  - Contract management (계약 관리)
  - Agreement signing (동의서/서약)
  - Leave management (휴가)
  - Benefits enrollment

### 3.4 Contract Renewal (계약 갱신)
- **Status:** `ACTIVE` → `CONTRACT_RENEWAL`
- **Trigger:** Contract expiration approaching (90 days before)
- **Features:**
  - Contract renewal notification
  - Terms modification proposals
  - Digital signature for renewal

### 3.5 Offboarding (퇴사)
- **Status:** `ACTIVE` → `OFFBOARDING` → `INACTIVE`
- **Trigger:** Resignation submitted or termination initiated
- **Features:**
  - Resignation request workflow
  - Handover checklist
  - Asset return tracking
  - Final payroll processing
  - Exit interview

---

## 4. Data Models

### User
```prisma
model User {
  id              String    @id @default(cuid())
  email           String    @unique
  password        String?
  tempPassword    String?   // 임시 비밀번호
  mustChangePassword Boolean @default(true)
  personalEmail   String?
  role            String    @default("EMPLOYEE")
  status          String    @default("PENDING")
  
  // Profile
  name            String
  phone           String?
  address         String?
  profileImage    String?
  birthDate       DateTime?
  
  // Employment
  department      String?
  position        String?
  hireDate        DateTime?
  employeeNumber  String?   @unique
  
  // Contract
  contractStart   DateTime?
  contractEnd     DateTime?
  contractType    String?
  
  // SSO/System Integration
  ssoEnabled      Boolean   @default(false)
  groupwareEnabled Boolean  @default(false)
  
  // Relations
  documents       Document[]
  healthCheck    HealthCheck?
  equipmentRequest EquipmentRequest?
  agreements      Agreement[]
  evaluations     Evaluation[]
  offboarding     Offboarding?
  systemAccounts  SystemAccount[]
  
  createdAt       DateTime  @default(now())
  updatedAt       DateTime  @updatedAt
}
```

### Document
```prisma
model Document {
  id          String   @id @default(cuid())
  userId      String
  type        String
  name        String
  fileUrl     String
  status      String   @default("PENDING")
  
  user        User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  createdAt   DateTime @default(now())
}
```

### HealthCheck (건강검진)
```prisma
model HealthCheck {
  id              String   @id @default(cuid())
  userId          String   @unique
  scheduledDate   DateTime?
  completedDate   DateTime?
  status          String   @default("PENDING") // PENDING, SCHEDULED, COMPLETED
  hospital        String?
  notes           String?
  
  user            User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  createdAt       DateTime @default(now())
  updatedAt       DateTime @updatedAt
}
```

### EquipmentRequest (계정 및 장비 신청)
```prisma
model EquipmentRequest {
  id              String   @id @default(cuid())
  userId          String   @unique
  
  // Laptop
  laptopModel     String?
  laptopApproved  Boolean  @default(false)
  
  // Monitor
  monitorCount    Int      @default(0)
  monitorApproved Boolean  @default(false)
  
  // Email/Account
  emailAccount    String?
  emailApproved   Boolean  @default(false)
  
  // System Access
  systemAccess    String?  // comma-separated systems
  systemsApproved Boolean  @default(false)
  
  // SSO/Groupware
  ssoAccount      String?
  ssoApproved     Boolean  @default(false)
  groupwareAccess String?
  groupwareApproved Boolean @default(false)
  
  status          String   @default("PENDING") // PENDING, APPROVED, REJECTED
  approvedBy      String?
  approvedAt      DateTime?
  
  user            User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  createdAt       DateTime @default(now())
  updatedAt       DateTime @updatedAt
}
```

### SystemAccount (자동 연동된 시스템 계정)
```prisma
model SystemAccount {
  id              String   @id @default(cuid())
  userId          String
  systemName      String   // SSO, GROUPWARE, EMAIL, etc.
  accountId       String?
  status          String   @default("PENDING") // PENDING, CREATED, ACTIVE, DEACTIVATED
  createdAt       DateTime @default(now())
  
  user            User     @relation(fields: [userId], references: [id], onDelete: Cascade)
}
```

### Agreement
```prisma
model Agreement {
  id          String   @id @default(cuid())
  userId      String
  type        String
  title       String
  content     String
  status      String   @default("PENDING")
  signedAt    DateTime?
  
  user        User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  createdAt   DateTime @default(now())
}
```

### Evaluation
```prisma
model Evaluation {
  id          String   @id @default(cuid())
  userId      String
  reviewerId  String?
  period      String
  type        String
  score       Int?
  goals       String?
  feedback    String?
  status      String   @default("PENDING")
  
  user        User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  createdAt   DateTime @default(now())
}
```

### Offboarding
```prisma
model Offboarding {
  id                String   @id @default(cuid())
  userId            String   @unique
  type              String
  status            String   @default("PENDING")
  requestDate       DateTime?
  lastWorkDate      DateTime?
  reason            String?

  handoverCompleted Boolean  @default(false)
  assetsReturned   Boolean  @default(false)
  finalPayrollDone Boolean  @default(false)
  exitInterviewDone Boolean  @default(false)

  user              User     @relation(fields: [userId], references: [id], onDelete: Cascade)
  createdAt         DateTime @default(now())
  updatedAt         DateTime @updatedAt
}
```

---

## 5. API Endpoints

### Auth
- `POST /api/auth/register` - Register with personal email (Pre-onboarding)
- `POST /api/auth/login` - Login with credentials
- `POST /api/auth/change-password` - Change temporary password

### Users
- `GET /api/users` - List users (HR/Admin)
- `GET /api/users/[id]` - Get user details
- `PATCH /api/users/[id]` - Update user
- `POST /api/users/[id]/approve-onboarding` - HR approval triggers system integration

### HealthCheck
- `GET /api/health-check` - Get health check status
- `POST /api/health-check` - Schedule health check
- `PATCH /api/health-check/[id]` - Update health check status

### Equipment
- `GET /api/equipment` - Get equipment request
- `POST /api/equipment` - Submit equipment request
- `PATCH /api/equipment/[id]` - Approve/Reject equipment request (HR)

### System Accounts
- `GET /api/system-accounts` - Get system accounts
- `POST /api/system-accounts` - Create system account (simulated)
- `PATCH /api/system-accounts/[id]/activate` - Activate account

### Documents
- `GET /api/documents` - List documents
- `POST /api/documents` - Upload document
- `PATCH /api/documents/[id]` - Approve/Reject document

### Agreements
- `GET /api/agreements` - List agreements
- `POST /api/agreements` - Create agreement template
- `POST /api/agreements/[id]/sign` - Sign agreement

### Evaluations
- `GET /api/evaluations` - List evaluations
- `POST /api/evaluations` - Create evaluation
- `PATCH /api/evaluations/[id]` - Submit evaluation

### Offboarding
- `POST /api/offboarding/request` - Request offboarding
- `PATCH /api/offboarding/[id]` - Update offboarding status

---

## 6. UI Pages

### Public
- `/` - Landing page
- `/login` - Login page
- `/register` - Pre-onboarding registration
- `/splash` - First login splash screen
- `/change-password` - Change temporary password

### Employee Dashboard
- `/dashboard` - Employee main dashboard
- `/profile` - Profile management
- `/health-check` - 건강검진 진행 상황
- `/equipment` - 계정 및 장비 신청
- `/documents` - Document upload/management
- `/agreements` - Agreement signing (근로계약서, 서약, 동의서)
- `/evaluations` - My evaluations

### HR/Admin Dashboard
- `/admin/employees` - Employee list
- `/admin/employees/[id]` - Employee detail
- `/admin/documents` - Document approval
- `/admin/health-check` - 건강검진 관리
- `/admin/equipment` - Equipment/계정 요청 승인
- `/admin/agreements` - Agreement management
- `/admin/evaluations` - Evaluation management
- `/admin/offboarding` - Offboarding requests

---

## 7. Onboarding Flow

```
1. Pre-onboarding (PENDING)
   └── HR creates employee → Personal email registration
   └── Submit documents (ID, Education, Career)
   └── HR approves documents → PRE_APPROVED

2. First Login (ONBOARDING)
   └── Login with company email + temp password
   └── Splash screen displayed
   └── Force password change
   └── Complete profile

3. Required Tasks
   └── 건강검진 일정 확인/진행
   └── 계정 및 장비 신청
   └── 근로계약서 서명
   └── 필수 동의서 서명 (NDA, 개인정보처리방침, 채용부칙)

4. HR Approval
   └── HR reviews onboarding completion
   └── Approve → ACTIVE
   └── Auto-provision: SSO, Groupware, Email, Systems
```

---

## 8. Acceptance Criteria

1. **Pre-onboarding:** User can register with personal email and submit required documents
2. **Onboarding:** 
   - First login shows splash screen
   - User must change temporary password
   - Complete health check tracking
   - Submit equipment/account requests
   - Sign labor contract and required agreements
3. **HR Approval:** System automatically integrates SSO, groupware, and system accounts
4. **Active Employment:** User can view and sign agreements, participate in evaluations
5. **Contract Renewal:** System notifies users 90 days before contract expiration
6. **Offboarding:** User can submit resignation and complete exit checklist
7. **Admin:** HR can manage all employee lifecycle stages

---

## 9. Docker Configuration

- **Base Image:** node:20-alpine
- **Database:** PostgreSQL 16
- **Environment:** Docker Compose for local development
- **Volume:** Persistent storage for uploads and database

---

## 10. Future Integrations

- **Calendar:** Google Calendar / Outlook integration for scheduling
- **Communication:** Slack / Teams integration for notifications
- **Document Signing:** DocuSign API for legally binding signatures
- **Payroll:** External payroll system integration
- **ATS:** Applicant Tracking System integration
