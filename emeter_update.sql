with
    --Show all those emeters that have is_invalid=1
    invalids as(
        select
            emeter.num
        from
            emeter
        where
            emeter.is_invalid=1
    ),
    -- check whether there are any readings from is_invalid=1 meters
    any_readings as(
        select
            ereading.value
        from
            ereading
            inner join emeter on ereading.emeter = emeter.emeter
        where
            emeter.is_invalid=0
    ),
    -- Check whether there are any links to is_invalid=1 meters
    --and if so, which accounts
    any_links as(
        select
            eaccount.old_num
        from
            elink
            inner join emeter on elink.emeter=emeter.emeter
            inner join eaccount on elink.eaccount=eaccount.eaccount
        where
        emeter.is_invalid=0
    ),
    --Check the discrepancy between emeter and eaccount
    --By looking at all the records on my branch
    discrepancy as(
        select
            emeter.old_num,
            emeter.num,
            emeter.name as emetername,
            emeter.comment as ecomment,
            elink.origin,
            eaccount.name as account_name,
            eaccount.num as acc_num,
            eaccount.comment as acc_comment
        from
            emeter
            inner join elink on elink.emeter=emeter.emeter
            inner join eaccount on elink.eaccount=eaccount.eaccount
    )
select * from discrepancy





