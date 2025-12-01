-- Find discrepancies between elink (links), emeter (meters), and eaccount (accounts)
WITH

-- 1. Orphan meters:
--    These are meters that do NOT appear in the elink table,
--    meaning they are not assigned or linked to any account.
orphan_meters AS (
    SELECT
         eaccount.eaccount AS account_id,
         eaccount.name as acc_name
    FROM
         eaccount
    WHERE
         eaccount.eaccount NOT IN (SELECT elink.eaccount FROM elink)
),

-- 2. Orphan accounts:
--    Accounts that have no associated meter.
--    Useful for identifying inactive, forgotten, or incorrectly imported accounts.
orphan_accounts AS (
    SELECT
        eaccount.eaccount AS account_id,
        eaccount.name AS acc_name,
        eaccount.comment AS comment
    FROM
        eaccount
    WHERE
        eaccount.eaccount NOT IN (SELECT elink.eaccount FROM elink)
),

-- 3. Meters linked to multiple accounts:
--    A meter should normally be linked to only ONE account.
--    If a single meter is linked to multiple accounts, this indicates a data conflict.
mult_acc AS (
    SELECT
        elink.emeter AS meter_id,
        COUNT(elink.eaccount) AS linked_accounts_count
    FROM
        elink
    GROUP BY
        elink.emeter
    HAVING COUNT(elink.eaccount) > 1
),

-- 4. Accounts linked to multiple meters:
--    Shows accounts that are linked to more than one meter.
--    This helps identify cases where an account may have been duplicated
--    or meters were incorrectly assigned.
aac_mult_mtrs AS (
    SELECT
        elink.eaccount AS account_id,
        COUNT(elink.emeter) AS linked_meters_count
    FROM
        elink
    GROUP BY
        elink.eaccount
    HAVING COUNT(elink.emeter) > 1
),

-- 5. Name mismatches:
--    Identifies differences between the meter's name and the account's name.
--    Names should ideally match unless there is a valid business reason, so mismatches
--    help highlight inconsistencies created during data entry or migration.
mis_match AS (
    SELECT
        emeter.emeter AS meter_id,
        eaccount.eaccount AS account_id,
        emeter.name AS meter_name,
        eaccount.name AS account_name
    FROM
        elink
    INNER JOIN emeter ON elink.emeter = emeter.emeter
    INNER JOIN eaccount ON elink.eaccount = eaccount.eaccount
    WHERE emeter.name <> eaccount.name
),

-- 6. Comment mismatches:
--    Detects inconsistencies in the comment fields.
--    A mismatch or a NULL vs non-NULL difference may indicate:
--      - incomplete records,
--      - conflicting descriptions,
--      - mistaken data entry.
comment_mismatch AS (
    SELECT
        emeter.emeter AS meter_id,
        eaccount.eaccount AS account_id,
        emeter.comment AS meter_comment,
        eaccount.comment AS account_comment
    FROM
        elink
    INNER JOIN emeter ON elink.emeter = emeter.emeter
    INNER JOIN eaccount ON elink.eaccount = eaccount.eaccount
    WHERE
        (emeter.comment <> eaccount.comment)
        OR (emeter.comment IS NULL AND eaccount.comment IS NOT NULL)
        OR (emeter.comment IS NOT NULL AND eaccount.comment IS NULL)
),

-- 7. Valid links:
--    Provides a clean reference of properly linked meter-account pairs.
--    Used as a baseline for verification and manual inspection.
--    Includes combined meter information and link origin for auditing.
valid_links AS (
    SELECT
        emeter.emeter AS meter_id,
        eaccount.eaccount AS account_id,
        CONCAT('num=', emeter.num, ', old_num=', emeter.old_num, ', name=', emeter.name) AS meter_info,
        eaccount.name AS account_name,
        CAST(elink.origin AS CHAR) AS link_origin
    FROM
        elink
    INNER JOIN emeter ON elink.emeter = emeter.emeter
    INNER JOIN eaccount ON elink.eaccount = eaccount.eaccount
)

SELECT * FROM valid_links;
