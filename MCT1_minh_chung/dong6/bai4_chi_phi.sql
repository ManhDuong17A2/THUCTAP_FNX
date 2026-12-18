-- Bai 4: Chi phi
-- Quy uoc: dong bi gan co = co_loi khac rong
GO
CREATE OR ALTER VIEW dbo.vw_chi_phi_du_an AS
SELECT
    p.project_id,
    p.project_name,
    p.project_type,
    p.status,
    p.budget_vnd,
    ISNULL(c.tong_ke_hoach, 0)  AS tong_ke_hoach,
    ISNULL(c.tong_thuc_te, 0)   AS tong_thuc_te,
    ISNULL(c.tong_thuc_te, 0) - ISNULL(c.tong_ke_hoach, 0) AS chenh_lech_vs_ke_hoach,
    p.budget_vnd - ISNULL(c.tong_thuc_te, 0)               AS ngan_sach_con_lai,
    CAST(100.0 * ISNULL(c.tong_thuc_te, 0) / NULLIF(p.budget_vnd, 0) AS DECIMAL(9,2)) AS pct_su_dung_ngan_sach,
    CAST(100.0 * ISNULL(c.tong_thuc_te, 0) / NULLIF(c.tong_ke_hoach, 0) AS DECIMAL(9,2)) AS pct_thuc_te_so_ke_hoach,
    ISNULL(c.so_dong, 0)        AS so_dong_chi_phi,
    ISNULL(c.so_dong_co_co, 0)  AS so_dong_bi_gan_co,
    CASE WHEN p.co_loi IS NOT NULL AND LTRIM(RTRIM(p.co_loi)) <> '' THEN 1 ELSE 0 END AS du_an_bi_gan_co
FROM dbo.projects p
LEFT JOIN (
    SELECT project_id,
           SUM(planned_amount_vnd) AS tong_ke_hoach,
           SUM(actual_amount_vnd)  AS tong_thuc_te,
           COUNT(*)                AS so_dong,
           SUM(CASE WHEN co_loi IS NOT NULL AND LTRIM(RTRIM(co_loi)) <> '' THEN 1 ELSE 0 END) AS so_dong_co_co
    FROM dbo.costs
    GROUP BY project_id
) c ON c.project_id = p.project_id;
GO
CREATE OR ALTER VIEW dbo.vw_chi_phi_hang_muc AS
SELECT
    cost_category,
    COUNT(*)                          AS so_dong,
    SUM(planned_amount_vnd)           AS tong_ke_hoach,
    SUM(actual_amount_vnd)            AS tong_thuc_te,
    SUM(actual_amount_vnd) - SUM(planned_amount_vnd) AS chenh_lech,
    CAST(100.0 * SUM(actual_amount_vnd) / NULLIF(SUM(planned_amount_vnd), 0) AS DECIMAL(9,2)) AS pct_thuc_te_so_ke_hoach,
    CAST(100.0 * SUM(actual_amount_vnd) / NULLIF(SUM(SUM(actual_amount_vnd)) OVER (), 0) AS DECIMAL(9,2)) AS pct_trong_tong_thuc_te
FROM dbo.costs
GROUP BY cost_category;
GO
CREATE OR ALTER VIEW dbo.vw_chi_phi_thang AS
SELECT
    DATEFROMPARTS(YEAR(cost_date), MONTH(cost_date), 1) AS thang,
    COUNT(*)                AS so_dong,
    SUM(planned_amount_vnd) AS tong_ke_hoach,
    SUM(actual_amount_vnd)  AS tong_thuc_te,
    SUM(CASE WHEN co_loi IS NOT NULL AND LTRIM(RTRIM(co_loi)) <> '' THEN 1 ELSE 0 END) AS so_dong_bi_gan_co
FROM dbo.costs
GROUP BY DATEFROMPARTS(YEAR(cost_date), MONTH(cost_date), 1);
GO
CREATE OR ALTER VIEW dbo.vw_chi_phi_ca_co AS
SELECT
    CASE WHEN co_loi IS NULL OR LTRIM(RTRIM(co_loi)) = '' THEN N'(khong co co)' ELSE co_loi END AS loai_co,
    COUNT(*)                AS so_dong,
    SUM(planned_amount_vnd) AS tong_ke_hoach,
    SUM(actual_amount_vnd)  AS tong_thuc_te
FROM dbo.costs
GROUP BY CASE WHEN co_loi IS NULL OR LTRIM(RTRIM(co_loi)) = '' THEN N'(khong co co)' ELSE co_loi END;
GO
