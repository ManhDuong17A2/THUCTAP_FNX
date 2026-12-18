"""Kiểm tra chuỗi Python -> SQL Server -> (Power BI) bằng dữ liệu mẫu."""
import pandas as pd
import pyodbc
from sqlalchemy import NVARCHAR, create_engine, text
from sqlalchemy.engine import URL

CHUOI = (r"DRIVER={ODBC Driver 18 for SQL Server};SERVER=localhost\SQLEXPRESS;"
         "Trusted_Connection=yes;TrustServerCertificate=yes")
CSDL = "TEST_KETNOI"


def main():
    # 1. Tạo CSDL thử (CREATE DATABASE phải chạy ở chế độ autocommit)
    conn = pyodbc.connect(CHUOI, autocommit=True)
    conn.execute(f"IF DB_ID('{CSDL}') IS NULL CREATE DATABASE {CSDL}")
    conn.close()
    print("1. Tạo CSDL: OK")

    # 2. pandas ghi bảng vào SQL Server
    mau = pd.DataFrame({
        "du_an": ["Dự án A", "Dự án A", "Dự án B"],
        "ke_hoach": [100, 200, 150],
        "thuc_te": [120, 190, 140],
    })
    url = URL.create("mssql+pyodbc",
                     query={"odbc_connect": f"{CHUOI};DATABASE={CSDL}"})
    engine = create_engine(url)
    mau.to_sql("chi_phi", engine, if_exists="replace", index=False,
               dtype={"du_an": NVARCHAR(100)})  # NVARCHAR giữ được dấu tiếng Việt
    print("2. Ghi bảng chi_phi: OK")

    # 3. Tạo view bằng SQL
    with engine.begin() as c:
        c.execute(text("""
            CREATE OR ALTER VIEW vw_chi_phi AS
            SELECT du_an,
                   SUM(ke_hoach) AS ke_hoach,
                   SUM(thuc_te) AS thuc_te,
                   SUM(thuc_te) - SUM(ke_hoach) AS chenh_lech
            FROM chi_phi
            GROUP BY du_an
        """))
    print("3. Tạo view vw_chi_phi: OK")

    # 4. Đọc lại và đối chiếu
    kq = pd.read_sql("SELECT * FROM vw_chi_phi ORDER BY du_an", engine)
    print(kq.to_string(index=False))
    assert kq["thuc_te"].sum() == mau["thuc_te"].sum(), "Tổng không khớp"
    assert list(kq["chenh_lech"]) == [10, -10], "Chênh lệch sai"
    assert list(kq["du_an"]) == ["Dự án A", "Dự án B"], "Lỗi tiếng Việt"
    print("4. Đối chiếu: OK. Tổng thực tế = 450")


if __name__ == "__main__":
    main()
