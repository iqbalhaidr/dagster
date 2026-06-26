from dagster_duckdb import DuckDBResource

import dagster as dg

POSTGRES_CONN_STR_ECOMMERCE = "postgresql://rawdb_superadmin:postgre@rawdb_postgre:5432/ecommerce"
POSTGRES_CONN_STR_MARKETING = "postgresql://rawdb_superadmin:postgre@rawdb_postgre:5432/marketing"

@dg.asset(
    compute_kind="duckdb",
    op_tags={"storage": "duckdb"} 
)
def rawdb_tables_ecommerce(data_warehouse: DuckDBResource) -> None:
    tables = ["order_customer", "seller", "product", "orders", "order_payment", "geolocation", "order_item", "order_review", "category_translation"]

    with data_warehouse.get_connection() as conn:
        # 1. Install and load DuckDB's native PostgreSQL extension
        conn.execute("INSTALL postgres;")
        conn.execute("LOAD postgres;")
        
        # 2. Attach the operational database as a readable source
        # This makes PG tables queryable as 'pg_source.table_name'
        conn.execute(f"ATTACH '{POSTGRES_CONN_STR_ECOMMERCE}' AS pg_source (TYPE postgres);")
        
        # 3. Replicate/Sync each table into the main DuckDB database
        for table in tables:
            # Drop old analytical table if it exists (for a full refresh strategy)
            conn.execute(f"DROP TABLE IF EXISTS {table};")
            
            # Create table and stream data directly from PostgreSQL
            conn.execute(f"CREATE TABLE {table} AS SELECT * FROM pg_source.{table};")
            
        # 4. Detach source to clean up connection pools
        conn.execute("DETACH pg_source;")

@dg.asset(
    compute_kind="duckdb",
    op_tags={"storage": "duckdb"} 
)
def rawdb_tables_marketing(data_warehouse: DuckDBResource) -> None:
    tables = ["closed_deal", "marketing_lead"]

    with data_warehouse.get_connection() as conn:
        # 1. Install and load DuckDB's native PostgreSQL extension
        conn.execute("INSTALL postgres;")
        conn.execute("LOAD postgres;")
        
        # 2. Attach the operational database as a readable source
        # This makes PG tables queryable as 'pg_source.table_name'
        conn.execute(f"ATTACH '{POSTGRES_CONN_STR_MARKETING}' AS pg_source (TYPE postgres);")
        
        # 3. Replicate/Sync each table into the main DuckDB database
        for table in tables:
            # Drop old analytical table if it exists (for a full refresh strategy)
            conn.execute(f"DROP TABLE IF EXISTS {table};")
            
            # Create table and stream data directly from PostgreSQL
            conn.execute(f"CREATE TABLE {table} AS SELECT * FROM pg_source.{table};")
            
        # 4. Detach source to clean up connection pools
        conn.execute("DETACH pg_source;")