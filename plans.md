# Планы выполнения запроса

Результаты `EXPLAIN (ANALYZE, BUFFERS)` для запроса с CTE из [скрипта проверки производительности](sql/04_explain.sql). В таблице `vocabulary.assignment` 3 007 назначений из [скрипта загрузки данных](sql/02_demo_data.sql).

## До создания индекса

```text
Sort  (cost=66.36..66.36 rows=1 width=42) (actual time=0.210..0.217 rows=3.00 loops=1)
  Sort Key: w.assignment_count DESC, g.group_id
  Sort Method: quicksort  Memory: 25kB
  Buffers: shared hit=21
  ->  Hash Join  (cost=65.29..66.35 rows=1 width=42) (actual time=0.199..0.208 rows=3.00 loops=1)
        Hash Cond: (g.group_id = w.group_id)
        Buffers: shared hit=21
        ->  Seq Scan on study_group g  (cost=0.00..1.04 rows=4 width=34) (actual time=0.027..0.029 rows=4.00 loops=1)
              Buffers: shared hit=1
        ->  Hash  (cost=65.28..65.28 rows=1 width=16) (actual time=0.157..0.160 rows=3.00 loops=1)
              Buckets: 1024  Batches: 1  Memory Usage: 5kB
              Buffers: shared hit=20
              ->  Subquery Scan on w  (cost=65.18..65.28 rows=1 width=16) (actual time=0.140..0.149 rows=3.00 loops=1)
                    Buffers: shared hit=20
                    ->  GroupAggregate  (cost=65.18..65.27 rows=1 width=16) (actual time=0.138..0.144 rows=3.00 loops=1)
                          Group Key: assignment.group_id
                          Filter: (count(*) >= 2)
                          Buffers: shared hit=20
                          ->  Sort  (cost=65.18..65.20 rows=6 width=8) (actual time=0.126..0.129 rows=6.00 loops=1)
                                Sort Key: assignment.group_id
                                Sort Method: quicksort  Memory: 25kB
                                Buffers: shared hit=20
                                ->  Seq Scan on assignment  (cost=0.00..65.10 rows=6 width=8) (actual time=0.006..0.119 rows=6.00 loops=1)
                                      Filter: ((assigned_on >= '2026-11-24'::date) AND (assigned_on < '2026-12-01'::date))
                                      Rows Removed by Filter: 3001
                                      Buffers: shared hit=20
Planning:
  Buffers: shared hit=57
Planning Time: 0.358 ms
Execution Time: 0.288 ms
```

## После создания индекса

```text
Sort  (cost=9.56..9.57 rows=1 width=42) (actual time=0.068..0.074 rows=3.00 loops=1)
  Sort Key: w.assignment_count DESC, g.group_id
  Sort Method: quicksort  Memory: 25kB
  Buffers: shared hit=4
  ->  Hash Join  (cost=8.49..9.55 rows=1 width=42) (actual time=0.060..0.068 rows=3.00 loops=1)
        Hash Cond: (g.group_id = w.group_id)
        Buffers: shared hit=4
        ->  Seq Scan on study_group g  (cost=0.00..1.04 rows=4 width=34) (actual time=0.002..0.004 rows=4.00 loops=1)
              Buffers: shared hit=1
        ->  Hash  (cost=8.48..8.48 rows=1 width=16) (actual time=0.055..0.057 rows=3.00 loops=1)
              Buckets: 1024  Batches: 1  Memory Usage: 5kB
              Buffers: shared hit=3
              ->  Subquery Scan on w  (cost=8.43..8.48 rows=1 width=16) (actual time=0.049..0.054 rows=3.00 loops=1)
                    Buffers: shared hit=3
                    ->  HashAggregate  (cost=8.43..8.47 rows=1 width=16) (actual time=0.048..0.051 rows=3.00 loops=1)
                          Group Key: assignment.group_id
                          Filter: (count(*) >= 2)
                          Batches: 1  Memory Usage: 32kB
                          Buffers: shared hit=3
                          ->  Index Only Scan using assignment_assigned_on_group_idx on assignment  (cost=0.28..8.40 rows=6 width=8) (actual time=0.036..0.039 rows=6.00 loops=1)
                                Index Cond: ((assigned_on >= '2026-11-24'::date) AND (assigned_on < '2026-12-01'::date))
                                Heap Fetches: 0
                                Index Searches: 1
                                Buffers: shared hit=3
Planning:
  Buffers: shared hit=14 read=4
Planning Time: 0.167 ms
Execution Time: 0.105 ms
```
