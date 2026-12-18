"""Bài 3: tạo bảng trong CSDL QLDA rồi nạp 8 tệp CSV sạch.

Chạy lại được nhiều lần: mỗi lần sẽ xóa bảng cũ và nạp lại từ đầu.
"""
import sys
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

THU_MUC = Path(__file__).resolve().parent
NGUON = THU_MUC.parent / "03_lam_sach_du_lieu" / "du_lieu_sach"
CHUOI = (r"DRIVER={ODBC Driver 18 for SQL Server};SERVER=localhost\SQLEXPRESS;"
         "DATABASE=QLDA;Trusted_Connection=yes;TrustServerCertificate=yes")

# Thứ tự nạp: bảng cha trước, bảng con sau
BANG = ["clients", "staff", "projects", "work_packages",
        "tasks", "assignments", "costs", "risks"]
COT_SO_NGUYEN = {"budget_vnd", "wp_value_vnd", "percent_complete", "allocation_pct",
                 "planned_amount_vnd", "actual_amount_vnd"}


def doc_csv(ten):
    d = pd.read_csv(NGUON / f"{ten}.csv", dtype=str, keep_default_na=False,
                    encoding="utf-8-sig")
    for cot in d.columns:
        if cot.endswith(("_date", "_start", "_end")):
            d[cot] = pd.to_datetime(d[cot].replace("", pd.NA), format="%Y-%m-%d")
        elif cot in COT_SO_NGUYEN:
            d[cot] = pd.to_numeric(d[cot]).astype("int64")
        elif cot == "actual_amount_goc":
            d[cot] = pd.to_numeric(d[cot])
        elif cot == "co_loi":
            d[cot] = d[cot].replace("", pd.NA)
    return d


def main():
    thieu = [t for t in BANG if not (NGUON / f"{t}.csv").exists()]
    if thieu:
        sys.exit(f"Chưa có tệp sạch trong {NGUON}: {', '.join(thieu)}. Hãy chạy bài 2 trước.")

    engine = create_engine(
        URL.create("mssql+pyodbc", query={"odbc_connect": CHUOI}),
        fast_executemany=True)

    # 1. Tạo bảng từ tao_bang.sql (mỗi câu lệnh kết thúc bằng dấu chấm phẩy)
    sql = (THU_MUC / "tao_bang.sql").read_text(encoding="utf-8")
    lenh = [c.strip() for c in sql.split(";") if c.strip()]
    with engine.begin() as c:
        for cau in lenh:
            c.exec_driver_sql(cau)
    print(f"1. Đã chạy {len(lenh)} câu lệnh tạo bảng")

    # 2. Nạp dữ liệu theo thứ tự cha trước, con sau
    csv_dong = {}
    for t in BANG:
        d = doc_csv(t)
        csv_dong[t] = len(d)
        d.to_sql(t, engine, schema="dbo", if_exists="append", index=False, chunksize=2000)
        print(f"2. Nạp {t}: {len(d)} dòng")

    # 3. Đối chiếu
    loi = []
    with engine.connect() as c:
        for t in BANG:
            n = c.execute(text(f"SELECT COUNT(*) FROM dbo.{t}")).scalar()
            if n != csv_dong[t]:
                loi.append(f"{t}: CSV {csv_dong[t]} dòng, CSDL {n} dòng")
        tien_csv = doc_csv("costs")["actual_amount_vnd"].sum()
        tien_db = c.execute(text("SELECT SUM(actual_amount_vnd) FROM dbo.costs")).scalar()
        if tien_csv != tien_db:
            loi.append(f"Tổng chi thực tế: CSV {tien_csv:,} | CSDL {tien_db:,}")
        tv = c.execute(text("SELECT TOP 1 full_name FROM dbo.staff")).scalar()
        if "?" in tv:
            loi.append("Tiếng Việt bị mất dấu")
        fk = c.execute(text("SELECT COUNT(*) FROM sys.foreign_keys")).scalar()
        print(f"3. Số khóa ngoại: {fk} (cần 8) | Tổng chi thực tế: {tien_db:,}")
        if fk != 8:
            loi.append(f"Số khóa ngoại là {fk}, cần 8")

    if loi:
        sys.exit("CÓ LỖI:\n- " + "\n- ".join(loi))
    print("Xong. Số dòng và tổng tiền khớp với tệp CSV.")


if __name__ == "__main__":
    main()
