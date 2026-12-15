-- ⑧ ポリシー行テーブル（AIポリシー・レベル制） — SPEC_phase1 §9
-- 人間が起案・承認する行（A〜I相当）。WACA Loopは読む（配達係）だけで、承認・書換えはしない（境界）。
-- <DS_FEEDBACK> is substituted from the DS_FEEDBACK env var by scripts/init_bigquery.py.
-- Dimension table (like terms) — no PARTITION BY.
-- Scope-axis waiver (§2.1): rows are internal/normal governance prose by design — no
-- audience/sensitivity columns yet. Add the axes BEFORE any sensitive/partner-visible
-- policy row is introduced.
-- 業務行は level(活用レベル 0/1/2 = 誰が出口を確定するか)、下限行は level NULL + is_floor。
CREATE TABLE IF NOT EXISTS `<DS_FEEDBACK>.policy` (
  row_id      STRING NOT NULL,        -- 人が付ける行ID（例 KYO-6。ゼロ埋めしない）。安定キー
  scope_unit  STRING NOT NULL,        -- 適用先 owner_unit。org.toml の [units] org = 組織全体の下限（§3.3）
  level       INT64,                  -- 活用レベル 0=AIを使わない|1=人が出口を確定|2=仕組みが出口を確定（業務行のみ。下限行は NULL）
  line        STRING NOT NULL,        -- 「〜すること」対象の行為
  effect      STRING,                 -- 「どう効かせる/迂回するか」 下限の迂回路 / 条件
  is_floor    BOOL   NOT NULL,        -- 下限行。Level にかかわらず例外なく適用（下位で上書き不可）
  status      STRING NOT NULL,        -- approved|trial|draft（配達は approved/trial のみ）
  version     INT64  NOT NULL,
  trigger_kinds ARRAY<STRING>,        -- この行を発火させる data_kinds（§9.4。人が書きWACA Loopは読むだけ）
  created_at  TIMESTAMP NOT NULL,
  updated_at  TIMESTAMP NOT NULL
);
