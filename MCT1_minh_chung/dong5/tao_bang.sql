-- Tạo 8 bảng cho CSDL QLDA. Chạy lại được nhiều lần: xóa bảng con trước, bảng cha sau.
DROP TABLE IF EXISTS dbo.assignments;
DROP TABLE IF EXISTS dbo.costs;
DROP TABLE IF EXISTS dbo.risks;
DROP TABLE IF EXISTS dbo.tasks;
DROP TABLE IF EXISTS dbo.work_packages;
DROP TABLE IF EXISTS dbo.projects;
DROP TABLE IF EXISTS dbo.staff;
DROP TABLE IF EXISTS dbo.clients;

CREATE TABLE dbo.clients (
    client_id     VARCHAR(10)   NOT NULL PRIMARY KEY,
    client_name   NVARCHAR(100) NOT NULL,
    client_group  NVARCHAR(50)  NOT NULL,
    region        NVARCHAR(30)  NOT NULL
);

CREATE TABLE dbo.staff (
    staff_id    VARCHAR(10)   NOT NULL PRIMARY KEY,
    full_name   NVARCHAR(100) NOT NULL,
    role        NVARCHAR(100) NOT NULL,
    department  NVARCHAR(100) NOT NULL,
    join_date   DATE          NOT NULL
);

CREATE TABLE dbo.projects (
    project_id     VARCHAR(10)   NOT NULL PRIMARY KEY,
    project_name   NVARCHAR(200) NOT NULL,
    client_id      VARCHAR(10)   NOT NULL REFERENCES dbo.clients(client_id),
    client_name    NVARCHAR(100) NOT NULL,
    project_type   NVARCHAR(100) NOT NULL,
    manager_id     VARCHAR(10)   NOT NULL REFERENCES dbo.staff(staff_id),
    planned_start  DATE          NOT NULL,
    planned_end    DATE          NOT NULL,
    actual_start   DATE          NOT NULL,
    actual_end     DATE          NULL,
    budget_vnd     BIGINT        NOT NULL,
    status         NVARCHAR(30)  NOT NULL,
    co_loi         NVARCHAR(200) NULL
);

CREATE TABLE dbo.work_packages (
    wp_id          VARCHAR(10)   NOT NULL PRIMARY KEY,
    project_id     VARCHAR(10)   NOT NULL REFERENCES dbo.projects(project_id),
    wp_name        NVARCHAR(200) NOT NULL,
    planned_start  DATE          NOT NULL,
    planned_end    DATE          NOT NULL,
    wp_value_vnd   BIGINT        NOT NULL,
    status         NVARCHAR(30)  NOT NULL
);

CREATE TABLE dbo.tasks (
    task_id           VARCHAR(10)   NOT NULL PRIMARY KEY,
    wp_id             VARCHAR(10)   NOT NULL REFERENCES dbo.work_packages(wp_id),
    task_name         NVARCHAR(200) NOT NULL,
    priority          NVARCHAR(20)  NOT NULL,
    planned_start     DATE          NOT NULL,
    planned_end       DATE          NOT NULL,
    actual_start      DATE          NULL,
    actual_end        DATE          NULL,
    percent_complete  INT           NOT NULL,
    status            NVARCHAR(30)  NOT NULL,
    co_loi            NVARCHAR(200) NULL
);

CREATE TABLE dbo.assignments (
    assignment_id   VARCHAR(10)  NOT NULL PRIMARY KEY,
    task_id         VARCHAR(10)  NOT NULL REFERENCES dbo.tasks(task_id),
    staff_id        VARCHAR(10)  NOT NULL REFERENCES dbo.staff(staff_id),
    role_in_task    NVARCHAR(50) NOT NULL,
    allocation_pct  INT          NOT NULL,
    assigned_date   DATE         NOT NULL
);

CREATE TABLE dbo.costs (
    cost_id             VARCHAR(10)   NOT NULL PRIMARY KEY,
    project_id          VARCHAR(10)   NOT NULL REFERENCES dbo.projects(project_id),
    cost_category       NVARCHAR(50)  NOT NULL,
    description         NVARCHAR(200) NOT NULL,
    planned_amount_vnd  BIGINT        NOT NULL,
    actual_amount_vnd   BIGINT        NOT NULL,
    cost_date           DATE          NOT NULL,
    co_loi              NVARCHAR(200) NULL,
    actual_amount_goc   DECIMAL(18,2) NOT NULL
);

CREATE TABLE dbo.risks (
    risk_id          VARCHAR(10)   NOT NULL PRIMARY KEY,
    project_id       VARCHAR(10)   NOT NULL REFERENCES dbo.projects(project_id),
    risk_category    NVARCHAR(50)  NOT NULL,
    description      NVARCHAR(200) NOT NULL,
    severity         NVARCHAR(20)  NOT NULL,
    status           NVARCHAR(30)  NOT NULL,
    identified_date  DATE          NOT NULL,
    resolved_date    DATE          NULL,
    co_loi           NVARCHAR(200) NULL
);
