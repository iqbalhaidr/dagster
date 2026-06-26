from dagster_duckdb import DuckDBResource

import dagster as dg

# Ini masih temporary? supaya permanent harus di mount di compose.yaml?
data_warehouse = DuckDBResource(database="/tmp/data_warehouse/data_warehouse.duckdb")

@dg.definitions
def resources() -> dg.Definitions:
    return dg.Definitions(
        resources={
            "data_warehouse": data_warehouse
        }
    )
