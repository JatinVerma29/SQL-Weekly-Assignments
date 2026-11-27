SELECT TOP 50
    qs.last_execution_time,
    st.text AS SQL_Query
FROM sys.dm_exec_query_stats AS qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) AS st
ORDER BY qs.last_execution_time DESC;
