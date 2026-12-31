BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'f5bce1a1-4c5d-4ede-be25-5e0acda186e2'
      AND date = DATE '2026-12-31'
      AND workshop_code = 'KING'
      AND amount_in = 0
      AND amount_out = 9332339
      AND so_id IS NULL
      AND (
        (reference = 'PENJUALAN' AND payment_method = 'BCA')
        OR (reference = 'KOREKSI HPP GUDANG' AND payment_method = 'Virtual')
      )
  ) THEN
    RAISE EXCEPTION 'Target Gudang HPP adjustment no longer matches expected state';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = '1038d162-84b5-4d3a-b06b-349a7e0e47dc'
      AND date = DATE '2026-12-31'
      AND workshop_code = 'KING'
      AND amount_in = 0
      AND amount_out = 2062447
      AND so_id IS NULL
      AND (
        (reference = 'PENJUALAN' AND payment_method = 'BCA')
        OR (reference = 'KOREKSI HPP GLOBAL' AND payment_method = 'Virtual')
      )
  ) THEN
    RAISE EXCEPTION 'Target Global HPP adjustment no longer matches expected state';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'a12d11b0-ae7d-4f2e-8b63-6a6ef423c1c1'
      AND NOT (
        date = DATE '2026-12-31' AND reference = 'KOREKSI HPP GUDANG'
        AND description = '[KOREKSI HPP GUDANG] Koreksi pemakaian cup KING Desember 2026'
        AND payment_method = 'Virtual' AND amount_in = 9332339 AND amount_out = 0
        AND workshop_code = 'GUDANG' AND so_id IS NULL
      )
  ) THEN
    RAISE EXCEPTION 'Gudang counterpart ID already exists with unexpected values';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'c93d2a24-76f8-4bc5-bb8b-02d6c03f4d91'
      AND NOT (
        date = DATE '2026-12-31' AND reference = 'KOREKSI HPP GLOBAL'
        AND description = '[KOREKSI HPP GLOBAL] Koreksi pemakaian Global dan mesin KING Desember 2026'
        AND payment_method = 'Virtual' AND amount_in = 2062447 AND amount_out = 0
        AND workshop_code = 'GLOBAL' AND so_id IS NULL
      )
  ) THEN
    RAISE EXCEPTION 'Global counterpart ID already exists with unexpected values';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.system_settings
    WHERE key = 'dropdown_config'
      AND jsonb_typeof(value->'transaction_reference') = 'array'
  ) THEN
    RAISE EXCEPTION 'Transaction reference dropdown settings are missing or invalid';
  END IF;
END $$;

UPDATE public.transactions
SET reference = 'KOREKSI HPP GUDANG', payment_method = 'Virtual'
WHERE id = 'f5bce1a1-4c5d-4ede-be25-5e0acda186e2'
  AND reference = 'PENJUALAN' AND payment_method = 'BCA';

UPDATE public.transactions
SET reference = 'KOREKSI HPP GLOBAL', payment_method = 'Virtual'
WHERE id = '1038d162-84b5-4d3a-b06b-349a7e0e47dc'
  AND reference = 'PENJUALAN' AND payment_method = 'BCA';

INSERT INTO public.transactions (
  id, date, reference, description, payment_method, amount_in, amount_out, workshop_code, so_id
)
VALUES
  (
    'a12d11b0-ae7d-4f2e-8b63-6a6ef423c1c1', DATE '2026-12-31', 'KOREKSI HPP GUDANG',
    '[KOREKSI HPP GUDANG] Koreksi pemakaian cup KING Desember 2026', 'Virtual', 9332339, 0,
    'GUDANG', NULL
  ),
  (
    'c93d2a24-76f8-4bc5-bb8b-02d6c03f4d91', DATE '2026-12-31', 'KOREKSI HPP GLOBAL',
    '[KOREKSI HPP GLOBAL] Koreksi pemakaian Global dan mesin KING Desember 2026', 'Virtual', 2062447, 0,
    'GLOBAL', NULL
  )
ON CONFLICT (id) DO NOTHING;

UPDATE public.system_settings
SET value = jsonb_set(
  value,
  '{transaction_reference}',
  value->'transaction_reference' || '["KOREKSI HPP GUDANG"]'::jsonb,
  true
)
WHERE key = 'dropdown_config'
  AND NOT COALESCE((value->'transaction_reference') @> '["KOREKSI HPP GUDANG"]'::jsonb, false);

UPDATE public.system_settings
SET value = jsonb_set(
  value,
  '{transaction_reference}',
  value->'transaction_reference' || '["KOREKSI HPP GLOBAL"]'::jsonb,
  true
)
WHERE key = 'dropdown_config'
  AND NOT COALESCE((value->'transaction_reference') @> '["KOREKSI HPP GLOBAL"]'::jsonb, false);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'f5bce1a1-4c5d-4ede-be25-5e0acda186e2'
      AND reference = 'KOREKSI HPP GUDANG' AND payment_method = 'Virtual'
      AND workshop_code = 'KING' AND amount_out = 9332339
  ) OR NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = '1038d162-84b5-4d3a-b06b-349a7e0e47dc'
      AND reference = 'KOREKSI HPP GLOBAL' AND payment_method = 'Virtual'
      AND workshop_code = 'KING' AND amount_out = 2062447
  ) OR NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'a12d11b0-ae7d-4f2e-8b63-6a6ef423c1c1'
      AND reference = 'KOREKSI HPP GUDANG' AND payment_method = 'Virtual'
      AND workshop_code = 'GUDANG' AND amount_in = 9332339 AND amount_out = 0
  ) OR NOT EXISTS (
    SELECT 1 FROM public.transactions
    WHERE id = 'c93d2a24-76f8-4bc5-bb8b-02d6c03f4d91'
      AND reference = 'KOREKSI HPP GLOBAL' AND payment_method = 'Virtual'
      AND workshop_code = 'GLOBAL' AND amount_in = 2062447 AND amount_out = 0
  ) THEN
    RAISE EXCEPTION 'HPP adjustment reclassification verification failed';
  END IF;
END $$;

COMMIT;
