with
    -- 1️⃣ Identify accounts that appear to be valid (have at least one link)
    -- These were previously referred to as "orphan accounts".
    -- Here we are simply listing accounts that DO have a link in elink.
    -- If elink.elink IS NOT NULL, it means the account is linked to a meter.
    missing_meters as(
        select
            eaccount.num,
            eaccount.name,
            elink.elink
        from
            eaccount
            left join elink on elink.eaccount = eaccount.eaccount
        where
            elink.elink is not null
    ),

    -- 2️⃣ Count how many links each account has.
    -- This helps us detect accounts that are linked more than once.
    -- The reason for this check is that the number of eaccounts is greater
    -- than the number of emeters in the system, which suggests possible duplication.
    x as(
        select
            eaccount.num as eaccount_num,
            count(elink.elink) as count
        from
            eaccount
            inner join elink on elink.eaccount = eaccount.eaccount
        group by
            eaccount.num
    ),

    -- 3️⃣ Check for accounts with duplicate links.
    -- If an account appears in elink more than once, it may indicate:
    --   - Data entry duplication
    --   - Incorrect splitting or merging of accounts
    --   - Historical links that were never cleaned up
    --
    -- However, in your results, no account had more than one link,
    -- meaning the issue is NOT from duplicate eaccount-to-meter links.
    --
    -- This raises a new question:
    -- 👉 Why does the system have more accounts than meters?
    -- Possibilities include:
    --   - Old accounts that no longer have meters
    --   - New accounts created before meters were assigned
    --   - Accounts that belong to the same physical meter
    --   - System migrations that created extra account rows
    duplicates as(
        select
            eaccount.num as eaccount_num,
            x.count,
            elink.elink,
            emeter.num
        from
            eaccount
            inner join x on x.eaccount_num = eaccount.num
            inner join elink on elink.eaccount = eaccount.eaccount
            inner join emeter on elink.emeter = emeter.emeter
        where
            x.count > 2
    ),

    -- Get the accounts that have no link to a meter at all.
    orphan_accounts as(
        SELECT
            eaccount.eaccount,
            eaccount.num AS account_number,
            eaccount.name AS account_name
        FROM
            eaccount
        LEFT JOIN
            elink ON elink.eaccount = eaccount.eaccount
        WHERE
            elink.elink IS NULL
    )
select * from orphan_accounts
