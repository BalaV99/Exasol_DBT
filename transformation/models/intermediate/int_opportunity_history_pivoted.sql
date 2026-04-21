with history as (

    select * from {{ ref('stg_salesforce__opportunity_history') }}
    where isdeleted = false

),

ordered as (

    select
        opportunity_history_id,
        opportunityid,
        stagename,
        amount,
        probability,
        closedate,
        forecastcategory,
        createddate,

        row_number() over (
            partition by opportunityid
            order by createddate
        )                                               as stage_sequence,

        count(*) over (
            partition by opportunityid
        )                                               as total_stage_changes,

        lag(stagename) over (
            partition by opportunityid
            order by createddate
        )                                               as previous_stage_name,

        lead(stagename) over (
            partition by opportunityid
            order by createddate
        )                                               as next_stage_name,

        lag(createddate) over (
            partition by opportunityid
            order by createddate
        )                                               as previous_stage_entered_at,

        lead(createddate) over (
            partition by opportunityid
            order by createddate
        )                                               as next_stage_entered_at,

        date_diff(
            'day',
            createddate,
            lead(createddate) over (
                partition by opportunityid
                order by createddate
            )
        )                                               as days_in_stage,

        amount - lag(amount) over (
            partition by opportunityid
            order by createddate
        )                                               as amount_delta,

        probability - lag(probability) over (
            partition by opportunityid
            order by createddate
        )                                               as probability_delta,

        case
            when lag(forecastcategory) over (
                partition by opportunityid
                order by createddate
            ) = 'Omitted' then 'New'
            when forecastcategory in ('Closed Won') then 'Won'
            when forecastcategory in ('Omitted') then 'Lost'
            else 'Active'
        end                                             as stage_status,

        case
            when row_number() over (
                partition by opportunityid
                order by createddate desc
            ) = 1 then true
            else false
        end                                             as is_current_stage

    from history

),

with_days_elapsed as (

    select
        *,
        -- now safe: previous_stage_entered_at is a plain column, not a window call
        date_diff(
            'day',
            previous_stage_entered_at,
            createddate
        )                                               as days_since_prev_stage,

        sum(
            date_diff(
                'day',
                previous_stage_entered_at,
                createddate
            )
        ) over (
            partition by opportunityid
            order by createddate
            rows between unbounded preceding and current row
        )                                               as cumulative_days_elapsed

    from ordered

)

select * from with_days_elapsed