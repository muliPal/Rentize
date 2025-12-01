-- We are trying to establish the discrepancy between elink and emeters
--Which meter has 2 connections
with
    -- List the emeters sorted by emeter number
    emeters as(
        select
            emeter.num,
            emeter.emeter
        from
            emeter
        order by
            emeter.emeter asc
    ),
    -- List all elinks
    elinks as(
        select
            emeter.num,
            elink.elink
        from
            elink
            inner join emeter on elink.emeter=emeter.emeter
        order by
            elink.elink asc
    ),
-- List all the elinks
    all_links as(
        select
            elink.elink,
            elink.emeter
        from
            elink
        order by
            elink.elink asc
)
select * from emeters