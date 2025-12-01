with
    -- Checking accounts with missing meters
    -- Which i called orphan accounts in my previous querry.
    missing_meters as(
        select
            eaccount.num,
            eaccount.name,
            elink.elink
        from
            eaccount
            left join elink on elink.eaccount=eaccount.eaccount
        where
            elink.elink is not null
    ),
    -- Formulate a table that has an account number and a count of the elinks.
    -- This was to help establish the accounts that were linked more than once.
    --This was brought about by the fact that we have more account numbers than
    -- there are meter numbers in the database.
    x as(
        select
            eaccount.num as eaccount_num,
            count(elink.elink)as count
        from
            eaccount
            inner join elink on elink.eaccount=eaccount.eaccount
        group by
            eaccount.num
    ),
    -- Are there accounts with duplicate links?
    -- The querry for checking acounts that are linked more that once shows that
    --there is no account that is linked twice so that means that there is a
    -- duplication of links.
    -- at this point, i still havent found anything yet that tries to explain why
    -- i have more eaccounts than e-emeters.
    -- What could i be missing?
    duplicates as(
    select
        eaccount.num as eaccount_num,
        x.count,
        elink.elink,
        emeter.num
    from
        eaccount
        inner join x on x.eaccount_num=eaccount.num
        inner join elink on elink.eaccount=eaccount.eaccount
        inner join emeter on elink.emeter=emeter.emeter
    where
        x.count>2
    )
select * from duplicates



