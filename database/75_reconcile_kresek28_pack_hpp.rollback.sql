-- Compensating rollback for database/75_reconcile_kresek28_pack_hpp.sql.
-- Restores only the saved HPP, two Virtual cost snapshots/transfers, and product HPP.

BEGIN;

DO $$
DECLARE
    v_product_count INTEGER;
    v_hpp_count INTEGER;
    v_cost_count INTEGER;
    v_transaction_count INTEGER;
    v_changed_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO v_product_count
    FROM public.products
    WHERE product_code = 'STG041' AND price_polos = 393.51;

    SELECT COUNT(*) INTO v_hpp_count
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
      AND hpp_price BETWEEN 300 AND 400;

    SELECT COUNT(*) INTO v_cost_count
    FROM public.sales_items
    WHERE id IN (
        '5b46f173-d769-4912-878e-3424474a9c21',
        '0ade496c-5b36-4de2-8e24-4ffbc331925a'
    )
      AND beli_global BETWEEN 1800000 AND 1900000;

    SELECT COUNT(*) INTO v_transaction_count
    FROM public.transactions
    WHERE payment_method = 'Virtual'
      AND (
          (id = '16fcaa17-38f2-4c46-bad4-e2dfa688ab65' AND amount_in BETWEEN 1800000 AND 2000000)
          OR (id = 'b1779607-d9cd-4d25-99d6-dc3e71119576' AND amount_out BETWEEN 1800000 AND 2000000)
          OR (id = '766d3bac-1676-4f48-a5ed-5c46eb6a6417' AND amount_in BETWEEN 3000000 AND 3500000)
          OR (id = '42779af8-9f49-4dd1-b0e4-83bd2eadb1e6' AND amount_out BETWEEN 3000000 AND 3500000)
      );

    IF v_product_count <> 1 OR v_hpp_count <> 21 OR v_cost_count <> 2 OR v_transaction_count <> 4 THEN
        RAISE EXCEPTION 'Rollback preconditions do not match the corrected state; stop and re-audit.';
    END IF;

    UPDATE public.transactions
    SET amount_in = CASE
            WHEN id = '16fcaa17-38f2-4c46-bad4-e2dfa688ab65' THEN 72230947.36842106
            WHEN id = '766d3bac-1676-4f48-a5ed-5c46eb6a6417' THEN 75816942.56666669
            ELSE amount_in
        END,
        amount_out = CASE
            WHEN id = 'b1779607-d9cd-4d25-99d6-dc3e71119576' THEN 72230947.36842106
            WHEN id = '42779af8-9f49-4dd1-b0e4-83bd2eadb1e6' THEN 75816942.56666669
            ELSE amount_out
        END
    WHERE id IN (
        '16fcaa17-38f2-4c46-bad4-e2dfa688ab65',
        'b1779607-d9cd-4d25-99d6-dc3e71119576',
        '766d3bac-1676-4f48-a5ed-5c46eb6a6417',
        '42779af8-9f49-4dd1-b0e4-83bd2eadb1e6'
    );

    GET DIAGNOSTICS v_changed_count = ROW_COUNT;
    IF v_changed_count <> 4 THEN
        RAISE EXCEPTION 'Expected to restore four paired Virtual ledger rows; changed %.', v_changed_count;
    END IF;

    UPDATE public.sales_items
    SET beli_global = beli_global * 40.0
    WHERE id IN (
        '5b46f173-d769-4912-878e-3424474a9c21',
        '0ade496c-5b36-4de2-8e24-4ffbc331925a'
    );

    UPDATE public.sales_items
    SET hpp_price = hpp_price * 40.0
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

    UPDATE public.products
    SET price_polos = 15740.23
    WHERE product_code = 'STG041';
END
$$;

COMMIT;
