Comment 1 : "–1: Conceptual diagrams shouldn’t show implementation markers, but your ERD labels attributes with PK/FK"

In the conceptual ER/UML diagram, we removed all implementation markers
(PK/FK tags) and showed the composite relationship conceptually.


Comment 2 : "–1: SCENARIO_METRO_RESULT references only period_begin in METRO_MONTHLY_PRICE, but the target PK is (metro_id, period_begin)."

We fixed the items that lost points. In the schema, SCENARIO_METRO_RESULT now includes
period_begin in its primary key and uses a composite foreign key (metro_id, period_begin)
to METRO_MONTHLY_PRICE, replacing the single-column reference.

In the normalization notes, we updated SCENARIO_METRO_RESULT’s key
to (scenario_id, metro_id, period_begin) and confirmed it remains in 3NF; The model
still has five or more entities.
