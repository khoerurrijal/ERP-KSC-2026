BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'f5bce1a1-4c5d-4ede-be25-5e0acda186e2'
      AND date = DATE '2026-12-31' AND reference = 'KOREKSI HPP GUDANG'
      AND payment_method = 'Virtual' AND workshop_code = 'KING'
      AND amount_in = 0 AND amount_out = 9332339 AND so_id IS NULL
  ) OR NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = '1038d162-84b5-4d3a-b06b-349a7e0e47dc'
      AND date = DATE '2026-12-31' AND reference = 'KOREKSI HPP GLOBAL'
      AND payment_method = 'Virtual' AND workshop_code = 'KING'
      AND amount_in = 0 AND amount_out = 2062447 AND so_id IS NULL
  ) THEN
    RAISE EXCEPTION 'HPP adjustment source rows are not in the expected migrated state';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'a12d11b0-ae7d-4f2e-8b63-6a6ef423c1c1'
      AND date = DATE '2026-12-31' AND reference = 'KOREKSI HPP GUDANG'
      AND payment_method = 'Virtual' AND workshop_code = 'GUDANG'
      AND amount_in = 9332339 AND amount_out = 0 AND so_id IS NULL
  ) OR NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'c93d2a24-76f8-4bc5-bb8b-02d6c03f4d91'
      AND date = DATE '2026-12-31' AND reference = 'KOREKSI HPP GLOBAL'
      AND payment_method = 'Virtual' AND workshop_code = 'GLOBAL'
      AND amount_in = 2062447 AND amount_out = 0 AND so_id IS NULL
  ) THEN
    RAISE EXCEPTION 'HPP adjustment counterpart rows are not in the expected migrated state';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.transactions
    WHERE reference IN ('KOREKSI HPP GUDANG', 'KOREKSI HPP GLOBAL')
      AND id NOT IN (
        'f5bce1a1-4c5d-4ede-be25-5e0acda186e2',
        '1038d162-84b5-4d3a-b06b-349a7e0e47dc',
        'a12d11b0-ae7d-4f2e-8b63-6a6ef423c1c1',
        'c93d2a24-76f8-4bc5-bb8b-02d6c03f4d91'
      )
  ) THEN
    RAISE EXCEPTION 'Additional transactions now use correction references; review before rollback';
  END IF;
END $$;

DELETE FROM public.transactions
WHERE id IN (
  'a12d11b0-ae7d-4f2e-8b63-6a6ef423c1c1',
  'c93d2a24-76f8-4bc5-bb8b-02d6c03f4d91'
);

UPDATE public.transactions
SET reference = 'PENJUALAN', payment_method = 'BCA'
WHERE id = 'f5bce1a1-4c5d-4ede-be25-5e0acda186e2'
  AND reference = 'KOREKSI HPP GUDANG' AND payment_method = 'Virtual';

UPDATE public.transactions
SET reference = 'PENJUALAN', payment_method = 'BCA'
WHERE id = '1038d162-84b5-4d3a-b06b-349a7e0e47dc'
  AND reference = 'KOREKSI HPP GLOBAL' AND payment_method = 'Virtual';

UPDATE public.system_settings AS settings
SET value = jsonb_set(
  settings.value,
  '{transaction_reference}',
  COALESCE((
    SELECT jsonb_agg(entry.value ORDER BY entry.ordinality)
    FROM jsonb_array_elements(settings.value->'transaction_reference') WITH ORDINALITY AS entry(value, ordinality)
    WHERE entry.value NOT IN ('"KOREKSI HPP GUDANG"'::jsonb, '"KOREKSI HPP GLOBAL"'::jsonb)
  ), '[]'::jsonb),
  true
)
WHERE settings.key = 'dropdown_config';

COMMIT;
