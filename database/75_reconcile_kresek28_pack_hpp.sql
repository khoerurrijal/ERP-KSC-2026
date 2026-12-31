-- 75_reconcile_kresek28_pack_hpp.sql
-- Normalize the confirmed PACK=40 HPP for Kresek 28 to PCS.
-- Corrects saved sales cost snapshots, the current product HPP, and only the
-- two confirmed inflated Virtual KING/GLOBAL transfers. No stock quantities,
-- payment-method balances, sales revenue, or royalty amounts are changed.

BEGIN;

DO $$
DECLARE
    v_old_product_count INTEGER;
    v_new_product_count INTEGER;
    v_old_hpp_count INTEGER;
    v_new_hpp_count INTEGER;
    v_old_cost_count INTEGER;
    v_new_cost_count INTEGER;
    v_old_transaction_count INTEGER;
    v_new_transaction_count INTEGER;
    v_changed_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_old_product_count
    FROM public.products
    WHERE product_code = 'STG041' AND price_polos = 15740.23;

    SELECT COUNT(*) INTO v_new_product_count
    FROM public.products
    WHERE product_code = 'STG041' AND price_polos = 393.51;

    IF v_old_product_count = 1 AND v_new_product_count = 0 THEN
        UPDATE public.products
        SET price_polos = ROUND(price_polos / 40.0, 2)
        WHERE product_code = 'STG041';
    ELSIF v_old_product_count <> 0 OR v_new_product_count <> 1 THEN
        RAISE EXCEPTION 'Unexpected Kresek 28 HPP state; stop and re-audit.';
    END IF;

    SELECT COUNT(*) INTO v_old_hpp_count
    FROM public.sales_items
    WHERE id IN (
        '4ac78aae-611a-4dc8-8d7f-a3066efbc758',
        'f4bfd3ef-5a68-4b44-95c9-a0e7189f1626',
        'cefd0236-d665-4623-b2f9-b2dc71176908',
        'af14a2ec-23c1-4e2d-adcd-88b7358b557d',
        '8769586c-1ed0-4448-bd90-367f3fad75be',
        'ad589554-1f87-4b9f-a7b7-6cc64d6e463f',
        '4cc1456f-f6ce-473d-bd5d-10960210886f',
        'ff471770-1453-4a13-8af9-43592dcb21a0',
        'da856b6f-ec90-4991-b01e-c47672b2d297',
        'f6fc2852-a709-463a-b164-ebf5a217d932',
        '98de81d8-7241-4be1-825a-4c5a92c51a05',
        '1d2800ca-86e9-4267-a71e-e795314fb206',
        '9f136415-cb13-41b0-9de1-dc34db7f6d5e',
        '516eab0e-d674-4316-972f-e66e82679904',
        'd1f82683-a33f-4882-a7ed-d31ebb8b920d',
        'cae39fc4-2e6d-409a-85f3-b57703e9673a',
        '74efe9bb-97d4-41e7-87b0-bc4b8165c59d',
        'a45477d5-f694-4378-b4e9-bf0512500c82',
        '9a8c9acd-b56d-42ae-b73c-d4e10ce99d8d',
        '5b46f173-d769-4912-878e-3424474a9c21',
        '0ade496c-5b36-4de2-8e24-4ffbc331925a'
    )
      AND product_code = 'STG041'
      AND unit = 'PCS'
      AND COALESCE(unit_multiplier, 1) = 1
      AND hpp_price > 10000;

    SELECT COUNT(*) INTO v_new_hpp_count
    FROM public.sales_items
    WHERE id IN (
        '4ac78aae-611a-4dc8-8d7f-a3066efbc758',
        'f4bfd3ef-5a68-4b44-95c9-a0e7189f1626',
        'cefd0236-d665-4623-b2f9-b2dc71176908',
        'af14a2ec-23c1-4e2d-adcd-88b7358b557d',
        '8769586c-1ed0-4448-bd90-367f3fad75be',
        'ad589554-1f87-4b9f-a7b7-6cc64d6e463f',
        '4cc1456f-f6ce-473d-bd5d-10960210886f',
        'ff471770-1453-4a13-8af9-43592dcb21a0',
        'da856b6f-ec90-4991-b01e-c47672b2d297',
        'f6fc2852-a709-463a-b164-ebf5a217d932',
        '98de81d8-7241-4be1-825a-4c5a92c51a05',
        '1d2800ca-86e9-4267-a71e-e795314fb206',
        '9f136415-cb13-41b0-9de1-dc34db7f6d5e',
        '516eab0e-d674-4316-972f-e66e82679904',
        'd1f82683-a33f-4882-a7ed-d31ebb8b920d',
        'cae39fc4-2e6d-409a-85f3-b57703e9673a',
        '74efe9bb-97d4-41e7-87b0-bc4b8165c59d',
        'a45477d5-f694-4378-b4e9-bf0512500c82',
        '9a8c9acd-b56d-42ae-b73c-d4e10ce99d8d',
        '5b46f173-d769-4912-878e-3424474a9c21',
        '0ade496c-5b36-4de2-8e24-4ffbc331925a'
    )
      AND product_code = 'STG041'
      AND unit = 'PCS'
      AND COALESCE(unit_multiplier, 1) = 1
      AND hpp_price BETWEEN 300 AND 400;

    IF v_old_hpp_count = 21 AND v_new_hpp_count = 0 THEN
        UPDATE public.sales_items
        SET hpp_price = hpp_price / 40.0
        WHERE id IN (
            '4ac78aae-611a-4dc8-8d7f-a3066efbc758',
            'f4bfd3ef-5a68-4b44-95c9-a0e7189f1626',
            'cefd0236-d665-4623-b2f9-b2dc71176908',
            'af14a2ec-23c1-4e2d-adcd-88b7358b557d',
            '8769586c-1ed0-4448-bd90-367f3fad75be',
            'ad589554-1f87-4b9f-a7b7-6cc64d6e463f',
            '4cc1456f-f6ce-473d-bd5d-10960210886f',
            'ff471770-1453-4a13-8af9-43592dcb21a0',
            'da856b6f-ec90-4991-b01e-c47672b2d297',
            'f6fc2852-a709-463a-b164-ebf5a217d932',
            '98de81d8-7241-4be1-825a-4c5a92c51a05',
            '1d2800ca-86e9-4267-a71e-e795314fb206',
            '9f136415-cb13-41b0-9de1-dc34db7f6d5e',
            '516eab0e-d674-4316-972f-e66e82679904',
            'd1f82683-a33f-4882-a7ed-d31ebb8b920d',
            'cae39fc4-2e6d-409a-85f3-b57703e9673a',
            '74efe9bb-97d4-41e7-87b0-bc4b8165c59d',
            'a45477d5-f694-4378-b4e9-bf0512500c82',
            '9a8c9acd-b56d-42ae-b73c-d4e10ce99d8d',
            '5b46f173-d769-4912-878e-3424474a9c21',
            '0ade496c-5b36-4de2-8e24-4ffbc331925a'
        );
    ELSIF v_old_hpp_count <> 0 OR v_new_hpp_count <> 21 THEN
        RAISE EXCEPTION 'Unexpected Kresek 28 sales HPP state; stop and re-audit.';
    END IF;

    SELECT COUNT(*) INTO v_old_cost_count
    FROM public.sales_items
    WHERE id IN (
        '5b46f173-d769-4912-878e-3424474a9c21',
        '0ade496c-5b36-4de2-8e24-4ffbc331925a'
    )
      AND product_code = 'STG041'
      AND beli_global > 70000000;

    SELECT COUNT(*) INTO v_new_cost_count
    FROM public.sales_items
    WHERE id IN (
        '5b46f173-d769-4912-878e-3424474a9c21',
        '0ade496c-5b36-4de2-8e24-4ffbc331925a'
    )
      AND product_code = 'STG041'
      AND beli_global BETWEEN 1800000 AND 1900000;

    SELECT COUNT(*) INTO v_old_transaction_count
    FROM public.transactions
    WHERE payment_method = 'Virtual'
      AND (
          (id = '16fcaa17-38f2-4c46-bad4-e2dfa688ab65' AND workshop_code = 'GLOBAL' AND ABS(amount_in - 72230947.36842106) < 0.01)
          OR (id = 'b1779607-d9cd-4d25-99d6-dc3e71119576' AND workshop_code = 'KING' AND reference = 'BAYAR KE GLOBAL' AND ABS(amount_out - 72230947.36842106) < 0.01)
          OR (id = '766d3bac-1676-4f48-a5ed-5c46eb6a6417' AND workshop_code = 'GLOBAL' AND ABS(amount_in - 75816942.56666669) < 0.01)
          OR (id = '42779af8-9f49-4dd1-b0e4-83bd2eadb1e6' AND workshop_code = 'KING' AND reference = 'BAYAR KE GLOBAL' AND ABS(amount_out - 75816942.56666669) < 0.01)
      );

    SELECT COUNT(*) INTO v_new_transaction_count
    FROM public.transactions
    WHERE payment_method = 'Virtual'
      AND (
          (id = '16fcaa17-38f2-4c46-bad4-e2dfa688ab65' AND workshop_code = 'GLOBAL' AND amount_in BETWEEN 1800000 AND 2000000)
          OR (id = 'b1779607-d9cd-4d25-99d6-dc3e71119576' AND workshop_code = 'KING' AND reference = 'BAYAR KE GLOBAL' AND amount_out BETWEEN 1800000 AND 2000000)
          OR (id = '766d3bac-1676-4f48-a5ed-5c46eb6a6417' AND workshop_code = 'GLOBAL' AND amount_in BETWEEN 3000000 AND 3500000)
          OR (id = '42779af8-9f49-4dd1-b0e4-83bd2eadb1e6' AND workshop_code = 'KING' AND reference = 'BAYAR KE GLOBAL' AND amount_out BETWEEN 3000000 AND 3500000)
      );

    IF v_old_transaction_count = 4 AND v_new_transaction_count = 0 AND v_old_cost_count = 2 AND v_new_cost_count = 0 THEN
        WITH deltas AS (
            SELECT so_id, SUM(beli_global - (beli_global / 40.0)) AS amount_delta
            FROM public.sales_items
            WHERE id IN (
                '5b46f173-d769-4912-878e-3424474a9c21',
                '0ade496c-5b36-4de2-8e24-4ffbc331925a'
            )
            GROUP BY so_id
        )
        UPDATE public.transactions t
        SET amount_in = CASE WHEN t.workshop_code = 'GLOBAL' THEN t.amount_in - d.amount_delta ELSE t.amount_in END,
            amount_out = CASE WHEN t.workshop_code = 'KING' THEN t.amount_out - d.amount_delta ELSE t.amount_out END
        FROM deltas d
        WHERE t.so_id = d.so_id
          AND t.payment_method = 'Virtual'
          AND t.id IN (
              '16fcaa17-38f2-4c46-bad4-e2dfa688ab65',
              'b1779607-d9cd-4d25-99d6-dc3e71119576',
              '766d3bac-1676-4f48-a5ed-5c46eb6a6417',
              '42779af8-9f49-4dd1-b0e4-83bd2eadb1e6'
          );

        GET DIAGNOSTICS v_changed_count = ROW_COUNT;
        IF v_changed_count <> 4 THEN
            RAISE EXCEPTION 'Expected four paired Virtual ledger rows; changed %.', v_changed_count;
        END IF;

        UPDATE public.sales_items
        SET beli_global = beli_global / 40.0
        WHERE id IN (
            '5b46f173-d769-4912-878e-3424474a9c21',
            '0ade496c-5b36-4de2-8e24-4ffbc331925a'
        );
    ELSIF v_old_transaction_count <> 0 OR v_new_transaction_count <> 4 OR v_old_cost_count <> 0 OR v_new_cost_count <> 2 THEN
        RAISE EXCEPTION 'Unexpected Kresek 28 Virtual ledger state; stop and re-audit.';
    END IF;
END
$$;

SELECT date, workshop_code, SUM(COALESCE(amount_in, 0)) AS amount_in, SUM(COALESCE(amount_out, 0)) AS amount_out
FROM public.transactions
WHERE date >= DATE '2026-11-01'
  AND date < DATE '2027-01-01'
  AND payment_method = 'Virtual'
  AND workshop_code IN ('KING', 'GLOBAL')
  AND (id IN (
      '16fcaa17-38f2-4c46-bad4-e2dfa688ab65',
      'b1779607-d9cd-4d25-99d6-dc3e71119576',
      '766d3bac-1676-4f48-a5ed-5c46eb6a6417',
      '42779af8-9f49-4dd1-b0e4-83bd2eadb1e6'
  ))
GROUP BY date, workshop_code
ORDER BY date, workshop_code;

SELECT product_code, price_polos
FROM public.products
WHERE product_code = 'STG041';

COMMIT;
