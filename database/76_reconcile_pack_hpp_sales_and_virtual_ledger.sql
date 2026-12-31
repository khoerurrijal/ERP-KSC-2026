-- 76_reconcile_pack_hpp_sales_and_virtual_ledger.sql
-- Convert only audited PCS x1 sales snapshots whose saved HPP still equals
-- per-PACK cost, for 13 products with a verified PACK matrix. Correct paired
-- Virtual KING/GLOBAL allocations; marketplace orders without a settlement
-- transfer are corrected in sales_items so their next batch uses the right HPP.
-- Cash, stock quantities, royalties, revenue, and PO receipt rows are untouched.

BEGIN;

CREATE TEMP TABLE _matrix_hpp_76_items (
    id uuid PRIMARY KEY, so_id uuid NOT NULL, product_code text NOT NULL,
    pack_multiplier numeric NOT NULL, old_hpp numeric NOT NULL, old_beli_global numeric NOT NULL
) ON COMMIT DROP;
INSERT INTO _matrix_hpp_76_items VALUES
('56823d6c-4214-4e2c-a206-c5da0592471c'::uuid, 'c6f50cb3-5b15-4b43-a7e5-47aa38c28308'::uuid, 'STG029', 100::numeric, 9500::numeric, 100000::numeric),
('39e3d6ed-0cba-4ee0-bae1-62ee5663acbd'::uuid, '4fdd43c9-72db-41fe-995e-89b283c26af6'::uuid, 'STG030', 100::numeric, 15700::numeric, 170000::numeric),
('3bd649e4-3152-450d-aa7f-1e5bab0129b2'::uuid, 'b6ab596a-a796-4a21-9250-2b91c89b722d'::uuid, 'STG030', 100::numeric, 15700::numeric, 100000::numeric),
('7b600b16-1d81-4e1d-b73a-1f784d75e8cc'::uuid, 'd10fc7c0-e1b7-4c2b-a532-03ddc8bca915'::uuid, 'STG030', 100::numeric, 15700::numeric, 85714.28571::numeric),
('12bb2fd5-26c8-4839-891a-31d2d39d6cac'::uuid, 'c19deee8-7663-44df-a77a-639a5c4b49f8'::uuid, 'STG111', 40::numeric, 11500::numeric, 78000::numeric),
('12fdb998-3038-4091-8451-cb357fe4d276'::uuid, '9f66cf1e-389c-46f2-8e37-b7ecb9f9b607'::uuid, 'STG111', 40::numeric, 11500::numeric, 50000::numeric),
('24c20a4d-5cfd-4257-828e-282aa1812d7f'::uuid, 'a3f8af9b-97dc-44be-8eb2-ecf651eceae4'::uuid, 'STG111', 40::numeric, 11500::numeric, 3250000::numeric),
('3ede6f5c-7dbc-46b6-b986-de7da31bac2a'::uuid, '5b278fbc-f984-4967-a07a-e9456edd5909'::uuid, 'STG111', 40::numeric, 11500::numeric, 357142.8571::numeric),
('535e72c2-98e0-44a7-bf57-fe4fa09e0355'::uuid, 'd05f2436-8c2e-40f2-9215-3f2f45e7665c'::uuid, 'STG111', 40::numeric, 11500::numeric, 1625000::numeric),
('580fc126-c26d-4697-88cb-7f008d8296df'::uuid, 'fc13ca63-6c5f-4ffb-b8fb-4a89c5bced50'::uuid, 'STG111', 40::numeric, 11500::numeric, 1625000::numeric),
('68e2ea16-6c0a-4105-9f4e-3469da030c9c'::uuid, 'eb840a66-8d50-4aa8-bdc5-c506f68e9b11'::uuid, 'STG111', 40::numeric, 11500::numeric, 325000::numeric),
('8b605cd1-b06a-4168-9d64-bf45cdaee63d'::uuid, '0c7be5e6-bc3b-4e14-923c-46e3a5f96a2c'::uuid, 'STG111', 40::numeric, 11500::numeric, 975000::numeric),
('a10d6559-2ca4-4698-8c6d-402345f1c30e'::uuid, '02fa9c5f-051d-4b59-a8c2-51cf258b0b2b'::uuid, 'STG111', 40::numeric, 11500::numeric, 162500::numeric),
('bd547cf3-2b67-4b77-8ef1-d394fb697965'::uuid, '3f8d0ce6-a2ea-4b20-b0fc-3b64f5c44dbe'::uuid, 'STG111', 40::numeric, 11500::numeric, 162500::numeric),
('ddf31b61-f9fc-48ab-bfc8-0d24f4172cac'::uuid, '60039ea8-0224-4f9e-b258-ac868d29e4c9'::uuid, 'STG111', 40::numeric, 11500::numeric, 162500::numeric),
('38577cb6-a67d-4cc8-8382-88cccc457759'::uuid, 'a4ccd271-2456-4a2f-9a2a-41c93012802a'::uuid, 'STG112', 20::numeric, 11500::numeric, 325000::numeric),
('43ad4dfb-b62b-463a-946c-18d28e62a76c'::uuid, '57a824c4-6a73-4e67-8712-e15837cea94d'::uuid, 'STG112', 20::numeric, 11500::numeric, 1950000::numeric),
('544bbad9-09ea-4d18-9c3f-67317ceab7ed'::uuid, '91cd1430-c3ea-405a-bbc2-e780482b0f52'::uuid, 'STG112', 20::numeric, 11500::numeric, 325000::numeric),
('5c379948-3b07-4723-a01b-dce50e00c8fb'::uuid, '5b278fbc-f984-4967-a07a-e9456edd5909'::uuid, 'STG112', 20::numeric, 11500::numeric, 357142.8571::numeric),
('5dd2b495-b451-4cd2-9d9f-6d46e17c85d8'::uuid, 'ccf9a41c-cac3-451f-bb17-e74ba0b694ca'::uuid, 'STG112', 20::numeric, 11500::numeric, 325000::numeric),
('6bb2f791-2ff2-4a80-8ebf-3ac345752428'::uuid, '2f05655d-ae55-4c18-8ba2-fc6409b6c301'::uuid, 'STG112', 20::numeric, 11500::numeric, 325000::numeric),
('79bb74de-d2b3-4375-a1c3-cb2302de5cd9'::uuid, 'c3f918c9-99b4-4c5e-b0ef-f4c38c78597e'::uuid, 'STG112', 20::numeric, 11500::numeric, 325000::numeric),
('8a2e9ea4-281b-49c0-a8f2-1c7f1d6261a2'::uuid, '5df13ab1-8550-46e9-9286-5a024a7e34f8'::uuid, 'STG112', 20::numeric, 11500::numeric, 650000::numeric),
('8ce06726-1682-45d7-bc15-92356e76d4a6'::uuid, '665a6590-8392-403a-b2aa-2f59e05d8091'::uuid, 'STG112', 20::numeric, 11500::numeric, 650000::numeric),
('8d17e98f-fe96-48fd-a1df-d820c78b1364'::uuid, 'd48bd10d-a437-4d4a-b943-8572f26469fb'::uuid, 'STG112', 20::numeric, 11500::numeric, 700000::numeric),
('b888d48d-21fc-4be2-8f4f-2892df15fbda'::uuid, '5d37236e-3c45-4345-8ece-ca384888ab1c'::uuid, 'STG112', 20::numeric, 11500::numeric, 325000::numeric),
('ba163c8a-c4a3-45c8-a67e-320f9d78ec26'::uuid, 'a3f8af9b-97dc-44be-8eb2-ecf651eceae4'::uuid, 'STG112', 20::numeric, 11500::numeric, 3250000::numeric),
('d85caa42-155d-4aed-ab43-b4677fb41afd'::uuid, '1adaf703-bfab-4181-b094-8c29ea5463ce'::uuid, 'STG112', 20::numeric, 11500::numeric, 400000::numeric),
('2f4aaeeb-a27f-48e7-8124-dd1c21656a87'::uuid, '5b278fbc-f984-4967-a07a-e9456edd5909'::uuid, 'STG113', 35::numeric, 22500::numeric, 357142.8571::numeric),
('3556e165-10d3-4782-af29-b3c5e3c1a83f'::uuid, '2bb5e21d-b5f8-4758-bb4a-e382cae9c180'::uuid, 'STG113', 35::numeric, 22500::numeric, 1600000::numeric),
('36f78374-3777-456d-aa7f-d403c956500c'::uuid, '6e147f0b-a1db-4cf3-a4db-01fe5a627d3f'::uuid, 'STG113', 35::numeric, 22500::numeric, 714285.7143::numeric),
('3b8d26bb-4eb4-42ac-84a6-9c7244227a0c'::uuid, '4a72f674-1457-481e-805d-c1749d86cfda'::uuid, 'STG113', 35::numeric, 22500::numeric, 714285.7143::numeric),
('90ee0ebc-8b93-4bc6-bea9-a7bcc224c22e'::uuid, '65214002-efe9-451c-b743-5a1b75b4b780'::uuid, 'STG113', 35::numeric, 22500::numeric, 714285.7143::numeric),
('9116de6c-8b76-45c9-91f0-228a5fa88f2c'::uuid, 'c077ca63-2850-4d4c-b24b-71639e2a8ecb'::uuid, 'STG113', 35::numeric, 22500::numeric, 357142.8571::numeric),
('94b71eb8-b141-489a-9878-4a31b7cabe9b'::uuid, '9f66cf1e-389c-46f2-8e37-b7ecb9f9b607'::uuid, 'STG113', 35::numeric, 22500::numeric, 50000::numeric),
('9d496e8c-5a28-4d9a-876b-a057408188e3'::uuid, 'ff4714fb-7701-443d-9de3-4e4acc45e93f'::uuid, 'STG113', 35::numeric, 22500::numeric, 24000::numeric),
('b8342995-337f-4bdb-ae6b-939056c21385'::uuid, 'f358e3a9-1cd1-46b5-b287-ed956118b984'::uuid, 'STG113', 35::numeric, 22500::numeric, 328571.4286::numeric),
('f95366f6-e584-41ad-8edc-84de4d91e8f0'::uuid, 'b3d048d9-81ed-4dad-85c0-8a75e69ae9ce'::uuid, 'STG113', 35::numeric, 22500::numeric, 400000::numeric),
('048ccef8-5cde-4fda-9fd2-51a18f5107ce'::uuid, 'e9a255d5-0e30-45e3-93a5-babbc9ca5748'::uuid, 'STG114', 30::numeric, 21166.666666666668::numeric, 11641666.666666668::numeric),
('2cd666d9-c82a-4f47-9c82-7722833e51fb'::uuid, 'ff4714fb-7701-443d-9de3-4e4acc45e93f'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 24000::numeric),
('35a9ad4a-04fa-411c-bc4d-433a12c6a591'::uuid, 'bb549461-e6da-493f-a9fb-5c2786a93143'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 400000::numeric),
('4b01146d-fb09-465f-9ac2-c7d7f86fc4ee'::uuid, '73f4aec0-6f25-4a25-b42a-90736334c8f5'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 350000::numeric),
('5aa48120-19df-45ea-8884-fbcbd9247fde'::uuid, 'd48bd10d-a437-4d4a-b943-8572f26469fb'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 700000::numeric),
('729ec0de-ca33-4bbc-86a9-0a1305f7370e'::uuid, '2bb5e21d-b5f8-4758-bb4a-e382cae9c180'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 1600000::numeric),
('7c12d717-acc5-4e1c-9364-dcfb6ca9108f'::uuid, 'a097e840-ce39-486e-952a-ee4b37dea0c9'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 400000::numeric),
('7cf23434-ea5c-46aa-b1bc-71796c6da7a2'::uuid, '51b79a61-73e9-4c45-8b27-2fca191e07bc'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 1200000::numeric),
('7d667068-0257-45b2-8630-e75979680471'::uuid, 'bcb682ee-35be-4d21-8663-4a693aba2e51'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 383333.3333::numeric),
('7febee1b-0d50-4599-890c-8f00e5089fc7'::uuid, 'e62e301a-7370-4975-bb9e-4a1f2d786088'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 800000::numeric),
('95f70f09-46a8-4d33-b89a-402846cd328d'::uuid, 'eedf4dac-c49e-4cfb-a425-fc5d08ac5293'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 909090.9091::numeric),
('9eba2704-3b2e-4793-8965-df42e6236923'::uuid, '1ec6286d-bb9d-4c80-bfcc-e023daea8b0c'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 400000::numeric),
('a6935d0d-09fd-4a25-9258-084361bd94f8'::uuid, 'b3d048d9-81ed-4dad-85c0-8a75e69ae9ce'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 400000::numeric),
('e076e0ca-2d08-48c5-926d-b02eb28b1925'::uuid, 'b3e2870b-8cfb-48fa-b6ba-de99412e9f35'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 1050000::numeric),
('ef48be29-81dc-440f-9340-8f7a8f13ed19'::uuid, '1adaf703-bfab-4181-b094-8c29ea5463ce'::uuid, 'STG114', 30::numeric, 21166.66667::numeric, 400000::numeric),
('0377f442-d1a3-4aa5-8be5-bd25be84aaa7'::uuid, '946341d3-2ab0-4591-b9c0-77088090a154'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 11931250::numeric),
('26c8d459-9722-40f3-a0e4-5f64d4979072'::uuid, '7980445a-8f6e-48ca-b971-ef00d427f668'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 520000::numeric),
('2e6bcc0f-3b79-4aae-b34b-f186fc0645b1'::uuid, 'b4ba6dd9-34d3-4c37-9f28-3cca7a39d56e'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 171428.5714::numeric),
('2fb81292-c2f5-4f23-b52a-61ffc5a99d82'::uuid, 'e225cc78-68c0-4a1f-be2b-93e37244716d'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 240000::numeric),
('32484c0b-2fa5-44d2-b955-2cd3d5246d6d'::uuid, 'a0bd6350-a975-4581-a740-f47dd371a7f6'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 240000::numeric),
('384b6826-90d2-4716-aa70-4e91507f0081'::uuid, 'd10fc7c0-e1b7-4c2b-a532-03ddc8bca915'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 85714.28571::numeric),
('3d7b4f71-1ccd-45c3-8081-3ac125e3d890'::uuid, 'c19deee8-7663-44df-a77a-639a5c4b49f8'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 78000::numeric),
('42e635bb-2578-4be5-afb6-cb2c39627eaa'::uuid, 'b6c3f81c-471b-4d5a-8c2d-10b662090713'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 85714.28571::numeric),
('6099be8a-e276-4490-bfe7-faebbdd7508e'::uuid, 'a147803e-0ce4-4be2-ae07-da4f64936473'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 85714.28571::numeric),
('60e585bc-e1e4-4f74-8604-edc0ca4d89c9'::uuid, 'b3e4d8dd-e997-4079-871e-0d0938b18829'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 17118750::numeric),
('64052df0-9f57-44c7-8642-759c5d71ac51'::uuid, '260ca85d-7de9-45eb-a41a-edf542b2aed2'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 85714.28571::numeric),
('70da07f9-1b39-4c07-800c-c197b99f3ba9'::uuid, 'dcc1f872-3241-40f2-9aa7-aecf0f28e6a8'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 720000::numeric),
('79a9f642-bb15-4a50-b273-e06890f7933f'::uuid, '2659ecf0-4861-4830-838e-c05348e8d4bc'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 260000::numeric),
('82209785-1e27-467e-8c26-9755db5df9bc'::uuid, 'dc5f6726-8aa1-4729-8c17-7cfdd004949a'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 227272.7273::numeric),
('83d5004a-a1b9-4aff-9b02-48861f7d56de'::uuid, '7ef4793f-9e3b-47e4-91d4-82fed7c07b94'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 85714.28571::numeric),
('8672c4b5-8e66-40af-8c91-7aed8dd5d6fd'::uuid, 'ebdcfd22-8b94-430b-8779-a75795447a7a'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 85714.28571::numeric),
('9b5cc1bb-540f-4865-9647-c5bb23ad5f34'::uuid, 'bf77f7b7-a168-4eed-a127-c8a50c99ec8b'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 514285.7143::numeric),
('9d85a406-5037-45c1-b1e4-37379ac346a9'::uuid, 'c3f918c9-99b4-4c5e-b0ef-f4c38c78597e'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 325000::numeric),
('a7ef0bc5-7bfd-4dd7-a172-f7144d186f10'::uuid, '62d05c7e-ee22-4c65-9eb2-50439d2913e5'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 520000::numeric),
('c53a0403-d7f4-45f2-b1c0-d921d625d421'::uuid, '9f66cf1e-389c-46f2-8e37-b7ecb9f9b607'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 50000::numeric),
('d08a6041-c478-47a1-9836-138ee639a9f3'::uuid, '19fc6d66-56d8-457a-92aa-285a9705abd5'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 85714.28571::numeric),
('d184987b-4f1f-49fc-a18c-d914db4128f6'::uuid, '208ccfd9-7046-473e-9cdf-aae8f5192646'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 5706250::numeric),
('d1fda56e-a6d3-41d7-849f-8342253536ac'::uuid, '33ddeee7-c454-475c-8e6b-5468fba5f13f'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 927272.7273::numeric),
('d30d1358-dfc9-409d-a2ab-d6fa1e718fc3'::uuid, '26bb55ab-ccc5-4397-8f54-37513f697cae'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 454545.4545::numeric),
('dce27f69-8e4f-4645-ab49-48184f520c16'::uuid, 'daa8e630-3bdf-4ea2-a886-d872c990b4f3'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 520000::numeric),
('f338a09c-cc73-4e59-86b7-73e435dc042b'::uuid, '1f8076af-a102-4159-bc24-07de2e0fa241'::uuid, 'STG120', 35::numeric, 5187.5::numeric, 6000::numeric),
('086b9b29-cb17-4565-a864-3b3f08fa4e0f'::uuid, '53611cff-ba9a-43b8-b2f6-8bab4246144f'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 60000::numeric),
('28fd9639-a00c-4cb5-8044-ce0beea091b7'::uuid, '51b79a61-73e9-4c45-8b27-2fca191e07bc'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 1200000::numeric),
('2b96540e-5fb0-48c8-9d2c-50e3f153a942'::uuid, '635b43bf-79b4-4463-a32a-3f97ac24a998'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 60000::numeric),
('4e9b5244-435e-4ef5-8f19-7d839c2e1ce0'::uuid, 'e939fdda-2f26-4fca-8c9d-d75faa7b176a'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 120000::numeric),
('5bee6790-2dd9-4c1f-997c-f834e045e183'::uuid, 'a0bd6350-a975-4581-a740-f47dd371a7f6'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 240000::numeric),
('65731c59-46a3-4fcc-a305-7cbd142317a4'::uuid, '2ebe98b5-b9c7-44e9-92a8-9733d9763ee7'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 260000::numeric),
('6c3a42e4-476f-43f8-827d-e0794e24076d'::uuid, 'a27b38f1-d71c-41aa-b635-9fd8cc445961'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 120000::numeric),
('7c893fc6-9343-47de-a308-81870ed41fb9'::uuid, 'dc5f6726-8aa1-4729-8c17-7cfdd004949a'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 227272.7273::numeric),
('87d785ae-dca9-429f-95d7-f9f1213e38cf'::uuid, '09d17fab-a8c9-486b-b44b-f95a75cc77ca'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 240000::numeric),
('8fb11256-d9fb-46ae-9760-1d9c0d971484'::uuid, 'dcc1f872-3241-40f2-9aa7-aecf0f28e6a8'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 720000::numeric),
('b6608caf-48a8-4177-b913-510cc0590150'::uuid, '11eeb0c3-08fc-4f0b-9266-3de8256be742'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 30000::numeric),
('b9f47a34-c92e-467f-b153-c4d855f92b27'::uuid, 'e225cc78-68c0-4a1f-be2b-93e37244716d'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 240000::numeric),
('d493a3c9-6a88-4401-aec3-906bb0b20a0f'::uuid, 'b14bf832-52bd-4f12-a4cc-65ff88f3fbf3'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 240000::numeric),
('e28870e7-54e5-4de3-b014-4847a09a1ef8'::uuid, '4e7ee66b-6eba-4e99-b0a6-258efd00b033'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 60000::numeric),
('ea1157f6-a5d3-4de3-b151-8aa4d35156d3'::uuid, '365b4875-3f40-4f6e-9fe3-d4b38d607d0d'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 240000::numeric),
('ebc7b950-6b04-4e63-a4e1-095e8978f486'::uuid, 'b6dabd12-9fa5-4837-ab02-7a8dc93d5f4a'::uuid, 'STG121', 25::numeric, 5514.285714::numeric, 520000::numeric),
('197390d9-8383-4b02-a2fa-bd071b47a641'::uuid, 'c6e526a8-b4cc-4595-b9d8-9631e4df2834'::uuid, 'STG126', 100::numeric, 19430::numeric, 160000::numeric),
('37a72525-86bd-41cf-a749-11179268395d'::uuid, 'c986af8f-b123-44f1-a0aa-5322ab279e09'::uuid, 'STG126', 100::numeric, 19430::numeric, 520000::numeric),
('3b7d9c75-ea92-4804-99e6-af62beebb675'::uuid, 'b62f5280-7bb3-4c99-8cb4-120da67e9d7f'::uuid, 'STG126', 100::numeric, 19430::numeric, 160000::numeric),
('01c2c127-67fc-482a-b775-ab83a742492a'::uuid, '2659ecf0-4861-4830-838e-c05348e8d4bc'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 260000::numeric),
('08641a1f-774b-4db1-8b9f-5399eda65d3f'::uuid, 'dcceebfc-c02d-4ddb-bca9-0935e44aceaa'::uuid, 'STG151', 25::numeric, 13346.153846153846::numeric, 58723076.92307693::numeric),
('199fbb0a-2fac-4341-8b01-72ef7f3b00d0'::uuid, 'b6dabd12-9fa5-4837-ab02-7a8dc93d5f4a'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('24c64680-d2d2-4136-a985-e3b3c6151d66'::uuid, '10024f56-002f-41d2-b639-90aa31a87cd1'::uuid, 'STG151', 25::numeric, 13346.153846153846::numeric, 29361538.461538464::numeric),
('2b087f41-057b-4270-8b7f-d56db8b834ab'::uuid, 'c986af8f-b123-44f1-a0aa-5322ab279e09'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('3fc41191-b59a-439c-8710-0d48aa132e97'::uuid, 'a7e4710b-95e3-487a-8294-56548a793802'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('4a2bf295-d579-4fe5-b42a-c5211e1a7181'::uuid, '81f7e233-4908-4cf9-ac03-65c865a6b166'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('52932831-8640-48ce-9af7-63a5b75c9776'::uuid, 'de664ae5-bce9-4229-a596-e92f09451a99'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('5610fb62-2f93-4baa-a619-92553199c794'::uuid, '208ccfd9-7046-473e-9cdf-aae8f5192646'::uuid, 'STG151', 25::numeric, 13346.153846153846::numeric, 14680769.230769232::numeric),
('69fc6110-d7f5-4a25-8e60-10737203946e'::uuid, 'eb781f0c-3a80-40dc-8f11-9bf37d566f61'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 560000::numeric),
('7d26bda1-53b6-449f-acc5-35fc72949d2b'::uuid, '65225afc-6d56-443c-8212-b6638986bb72'::uuid, 'STG151', 25::numeric, 13346.153846153846::numeric, 46044230.76923076::numeric),
('8cc2ac84-dbec-456d-be12-fb3c5d939bfa'::uuid, '5408791d-9141-41a1-a63a-a8055ddb5f04'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 1120000::numeric),
('8d0603bb-b0aa-4f0a-9ff2-bf5cbb57d06f'::uuid, '7980445a-8f6e-48ca-b971-ef00d427f668'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('92462136-06cd-480a-91db-8b85ee45fc21'::uuid, '81d6369e-d00d-426e-af59-97d06482dcde'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 260000::numeric),
('aac5c08a-1726-41f5-ad4f-dcd9fb2835ca'::uuid, '946341d3-2ab0-4591-b9c0-77088090a154'::uuid, 'STG151', 25::numeric, 13346.153846153846::numeric, 30696153.846153844::numeric),
('ab1e9a16-86e4-45f9-bd1e-b75358c3917c'::uuid, '62d05c7e-ee22-4c65-9eb2-50439d2913e5'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('c7f928e1-7f30-4810-83f5-e076fcd733c2'::uuid, 'd4f6edfd-dfdd-4c64-bb42-2069229a5cff'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 260000::numeric),
('eabc3df9-3201-4e3f-92ce-2e5b0b5806cd'::uuid, 'daa8e630-3bdf-4ea2-a886-d872c990b4f3'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 520000::numeric),
('f0754251-52f3-45b6-a672-065847a89dfe'::uuid, 'b3e4d8dd-e997-4079-871e-0d0938b18829'::uuid, 'STG151', 25::numeric, 13346.153846153846::numeric, 44042307.692307696::numeric),
('f561344e-5618-4bbb-bce2-436b62336c92'::uuid, '2ebe98b5-b9c7-44e9-92a8-9733d9763ee7'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 260000::numeric),
('f9b135bc-7a15-4669-80ac-f6f6f52e1d78'::uuid, '5795b3b3-74cf-4817-a0d4-a5299b6e3593'::uuid, 'STG151', 25::numeric, 13346.15385::numeric, 2040000::numeric),
('ee5d114c-aab2-483a-a83a-fa306160e7e3'::uuid, 'daa8e630-3bdf-4ea2-a886-d872c990b4f3'::uuid, 'STG164', 22::numeric, 23000::numeric, 520000::numeric),
('0ba83383-806c-40cd-b53f-01bb6fcbe323'::uuid, 'e15475c0-558f-46c5-b474-6f9754d5c476'::uuid, 'STG174', 55::numeric, 24600::numeric, 40590000::numeric),
('10c0963e-273a-47fb-9158-59ed13bbd98d'::uuid, 'e30fb512-6be7-41dc-ace4-5fb2ca9c8623'::uuid, 'STG174', 55::numeric, 24600::numeric, 454545.4545::numeric),
('19d45946-33ca-4b61-8454-13e4fb8849e0'::uuid, '1f1f715a-224f-46eb-8c37-f0e2206d0f75'::uuid, 'STG174', 55::numeric, 24600::numeric, 13530000.000000002::numeric),
('1f4b20a6-9a3a-458c-bed2-e2aaca409f91'::uuid, '26bb55ab-ccc5-4397-8f54-37513f697cae'::uuid, 'STG174', 55::numeric, 24600::numeric, 454545.4545::numeric),
('260ca2c6-edb5-4ecc-9e5b-2ced98be681c'::uuid, '33ddeee7-c454-475c-8e6b-5468fba5f13f'::uuid, 'STG174', 55::numeric, 24600::numeric, 927272.7273::numeric),
('2861ff9c-5ae6-4812-9fc6-d3aa24880756'::uuid, '24d05a9d-b110-4118-99ed-47a3b912c71d'::uuid, 'STG174', 55::numeric, 24600::numeric, 27060000.000000004::numeric),
('2a4e87bc-72de-4d01-bcf8-103b635f7050'::uuid, '7227277e-8e90-4231-aa23-6df1587a4274'::uuid, 'STG174', 55::numeric, 24600::numeric, 227272.7273::numeric),
('4f0a5629-4af5-47d4-abc5-9947b0b1fc10'::uuid, 'dc5f6726-8aa1-4729-8c17-7cfdd004949a'::uuid, 'STG174', 55::numeric, 24600::numeric, 227272.7273::numeric),
('52ef75fa-f18f-4d10-8bf1-b00df3e58bbb'::uuid, '3ced24a0-b072-459c-863e-b58c2c17761d'::uuid, 'STG174', 55::numeric, 24600::numeric, 454545.4545::numeric),
('53e014f8-b84c-40a9-83ff-00a945eb8cb4'::uuid, '3e4f880a-344a-4553-b5fa-e51af861fb93'::uuid, 'STG174', 55::numeric, 24600::numeric, 618181.8182::numeric),
('63b5f229-02c6-407d-8b35-fafffa0d5ade'::uuid, '6228bc55-64f1-4980-9909-f66372d935c6'::uuid, 'STG174', 55::numeric, 24600::numeric, 227272.7273::numeric),
('68c5a3dd-3e49-4c61-8d43-47cb7173408f'::uuid, '70c23529-6e3e-4ade-b92a-9f3eef36e663'::uuid, 'STG174', 55::numeric, 24600::numeric, 227272.7273::numeric),
('6a83e2cf-65c7-4e22-aba6-eb677192295e'::uuid, '2bb5e21d-b5f8-4758-bb4a-e382cae9c180'::uuid, 'STG174', 55::numeric, 24600::numeric, 1600000::numeric),
('6ef3b042-7e91-4fc0-96a0-c12b71d23251'::uuid, '416ee217-38b0-4781-adbd-2b930bc9b41f'::uuid, 'STG174', 55::numeric, 24600::numeric, 454545.4545::numeric),
('73cb7d84-8424-4433-97ea-0f62281a9de8'::uuid, '4dcaa827-3d9d-41da-bf10-dd23262bed50'::uuid, 'STG174', 55::numeric, 24600::numeric, 454545.4545::numeric),
('75d9fde2-12f1-4de9-b023-7347f1bbb1bf'::uuid, '1ec6286d-bb9d-4c80-bfcc-e023daea8b0c'::uuid, 'STG174', 55::numeric, 24600::numeric, 400000::numeric),
('a4038d7a-32e7-4f44-a563-a5d6cd0b3601'::uuid, '6073568b-fb96-4fc1-8dcc-c86b0ca783d0'::uuid, 'STG174', 55::numeric, 24600::numeric, 618181.8182::numeric),
('b26f3945-0ebc-43a6-9754-b22579154da0'::uuid, '43d40712-d961-462d-885b-d39a972e428c'::uuid, 'STG174', 55::numeric, 24600::numeric, 454545.4545::numeric),
('cb64c90a-2903-4e5d-ac1e-d76a96f50ef3'::uuid, '09ad241b-5021-40bc-abe7-8c08bea3e476'::uuid, 'STG174', 55::numeric, 24600::numeric, 227272.7273::numeric),
('d3887b90-1d4c-47ec-b308-49fcd08cc96e'::uuid, '4a72f674-1457-481e-805d-c1749d86cfda'::uuid, 'STG174', 55::numeric, 24600::numeric, 714285.7143::numeric),
('d3f1a943-1390-4a9f-a6f3-9b0fbbbc8466'::uuid, 'eedf4dac-c49e-4cfb-a425-fc5d08ac5293'::uuid, 'STG174', 55::numeric, 24600::numeric, 909090.9091::numeric),
('d835007d-96ba-49f4-ad5b-3bb72c1d228b'::uuid, '91aa2c53-2256-4805-9433-8030bdcbe83a'::uuid, 'STG174', 55::numeric, 24600::numeric, 42435000::numeric),
('e0d741d0-7b46-486e-86be-626684c4cfbc'::uuid, '64f681bb-78f9-4db9-9f66-4c49c6d92a09'::uuid, 'STG174', 55::numeric, 24600::numeric, 454545.4545::numeric),
('f1b12e15-8d85-43b3-aeef-97b2ad6da42b'::uuid, 'b3e2870b-8cfb-48fa-b6ba-de99412e9f35'::uuid, 'STG174', 55::numeric, 24600::numeric, 1050000::numeric),
('6bf94939-8efd-42f1-9308-fa9b1150e749'::uuid, 'acc9e458-c106-48b6-a092-f9e95e85ef64'::uuid, 'STG188', 80::numeric, 29500::numeric, 97350000.00000001::numeric);

CREATE TEMP TABLE _matrix_hpp_76_transactions (
    id uuid PRIMARY KEY, so_id uuid NOT NULL, workshop_code text NOT NULL,
    reference text, old_amount_in numeric, old_amount_out numeric
) ON COMMIT DROP;
INSERT INTO _matrix_hpp_76_transactions VALUES
('71e19aea-a009-483c-854d-267013ecc859'::uuid, '0c7be5e6-bc3b-4e14-923c-46e3a5f96a2c'::uuid, 'GLOBAL', NULL, 975000::numeric, 0::numeric),
('0a910252-513c-4c75-bc0c-aa9ef7c30ec0'::uuid, '0c7be5e6-bc3b-4e14-923c-46e3a5f96a2c'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 975000::numeric),
('adfa93c6-2723-474d-877e-848e6826fa18'::uuid, '10024f56-002f-41d2-b639-90aa31a87cd1'::uuid, 'GLOBAL', NULL, 29401538.461538464::numeric, NULL),
('f5275335-ac9c-4982-9d41-cc9651bbbea3'::uuid, '10024f56-002f-41d2-b639-90aa31a87cd1'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 29401538.461538464::numeric),
('1378ff78-6be0-4b6c-9ad6-2d02cd67fcc0'::uuid, '11eeb0c3-08fc-4f0b-9266-3de8256be742'::uuid, 'GLOBAL', NULL, 30000::numeric, 0::numeric),
('2113b9a5-a407-4113-9e67-fdaee87f5e8b'::uuid, '11eeb0c3-08fc-4f0b-9266-3de8256be742'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 30000::numeric),
('34ff7f87-de37-4a2f-8750-b191c64b9b82'::uuid, '1adaf703-bfab-4181-b094-8c29ea5463ce'::uuid, 'GLOBAL', NULL, 800000::numeric, 0::numeric),
('33ed9740-f892-4908-bff4-b2ba4a81c8ff'::uuid, '1adaf703-bfab-4181-b094-8c29ea5463ce'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 800000::numeric),
('99c9affc-f46a-458f-b5f8-5ddf77399f1e'::uuid, '1f1f715a-224f-46eb-8c37-f0e2206d0f75'::uuid, 'GLOBAL', NULL, 13540000.000000002::numeric, NULL),
('c9cb7226-44d8-4524-8c3a-01a4199b2fcf'::uuid, '1f1f715a-224f-46eb-8c37-f0e2206d0f75'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 13540000.000000002::numeric),
('5ee12c4b-a1e9-4c34-ab11-3e8d35ff0b7c'::uuid, '1f8076af-a102-4159-bc24-07de2e0fa241'::uuid, 'GLOBAL', NULL, 18000::numeric, 0::numeric),
('6d393366-e6e6-47c5-a78a-4465e4535d71'::uuid, '1f8076af-a102-4159-bc24-07de2e0fa241'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 18000::numeric),
('ece07312-38fc-44ba-8bbb-7d1d04f584bb'::uuid, '208ccfd9-7046-473e-9cdf-aae8f5192646'::uuid, 'GLOBAL', NULL, 20427019.230769232::numeric, NULL),
('0b4945d2-3b50-4aa0-8b21-6a7256f42364'::uuid, '208ccfd9-7046-473e-9cdf-aae8f5192646'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 20427019.230769232::numeric),
('07f3481c-e1fb-4877-a236-f546dccafb2d'::uuid, '24d05a9d-b110-4118-99ed-47a3b912c71d'::uuid, 'GLOBAL', NULL, 27080000.000000004::numeric, NULL),
('929c7b34-85a5-4424-a6ac-1e1362c63054'::uuid, '24d05a9d-b110-4118-99ed-47a3b912c71d'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 27080000.000000004::numeric),
('3c0ec90a-256d-450d-a244-3b70ab5c389c'::uuid, '33ddeee7-c454-475c-8e6b-5468fba5f13f'::uuid, 'GLOBAL', NULL, 1854545.4546::numeric, 0::numeric),
('e63d17ee-6201-4621-9b68-e30c65b5af78'::uuid, '33ddeee7-c454-475c-8e6b-5468fba5f13f'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1854545.4546::numeric),
('46a086b5-a3dc-4877-a8b8-5940a64f23a5'::uuid, '3e4f880a-344a-4553-b5fa-e51af861fb93'::uuid, 'GLOBAL', NULL, 618181.8182::numeric, 0::numeric),
('62a736e2-5c6e-4fc4-9f1d-649495fc8d79'::uuid, '3e4f880a-344a-4553-b5fa-e51af861fb93'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 618181.8182::numeric),
('31749f47-f4e6-4e49-897d-e3361ef3318a'::uuid, '4dcaa827-3d9d-41da-bf10-dd23262bed50'::uuid, 'GLOBAL', NULL, 454545.4545::numeric, 0::numeric),
('a8acd7ca-11cf-49a2-9906-0714fa821e5a'::uuid, '4dcaa827-3d9d-41da-bf10-dd23262bed50'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 454545.4545::numeric),
('81ad6540-f1c9-4463-8a88-233089ca73d3'::uuid, '4e7ee66b-6eba-4e99-b0a6-258efd00b033'::uuid, 'GLOBAL', NULL, 180000::numeric, 0::numeric),
('924f11a7-062e-429a-bb50-98c7b5a2df43'::uuid, '4e7ee66b-6eba-4e99-b0a6-258efd00b033'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 180000::numeric),
('4f0ec0f5-d6f3-4f33-a518-75910f929fb2'::uuid, '53611cff-ba9a-43b8-b2f6-8bab4246144f'::uuid, 'GLOBAL', NULL, 180000::numeric, 0::numeric),
('d733b769-2ec4-49de-ba04-e82c2c3fb22e'::uuid, '53611cff-ba9a-43b8-b2f6-8bab4246144f'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 180000::numeric),
('4ba50e8b-0b06-42a1-96fa-17aeb33c8a21'::uuid, '5408791d-9141-41a1-a63a-a8055ddb5f04'::uuid, 'GLOBAL', NULL, 1120000::numeric, 0::numeric),
('32207319-59ea-4a02-a869-5e78b94531cb'::uuid, '5408791d-9141-41a1-a63a-a8055ddb5f04'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1120000::numeric),
('58dc6382-dd47-4d2c-9097-799debf5fcfb'::uuid, '5795b3b3-74cf-4817-a0d4-a5299b6e3593'::uuid, 'GLOBAL', NULL, 2040000::numeric, 0::numeric),
('28382f3f-3976-40e2-b8a0-dcb69859f4ec'::uuid, '5795b3b3-74cf-4817-a0d4-a5299b6e3593'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 2040000::numeric),
('cd95c5c3-1f74-422c-835c-ca68b3b5cbdf'::uuid, '5d37236e-3c45-4345-8ece-ca384888ab1c'::uuid, 'GLOBAL', NULL, 325000::numeric, 0::numeric),
('38a8d190-f218-4c48-822d-25a503a8d885'::uuid, '5d37236e-3c45-4345-8ece-ca384888ab1c'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 325000::numeric),
('c9e3c74e-5f71-4d8e-aef3-bf0a66d9ee55'::uuid, '6073568b-fb96-4fc1-8dcc-c86b0ca783d0'::uuid, 'GLOBAL', NULL, 618181.8182::numeric, 0::numeric),
('3c3d6ff5-1423-41c5-aca0-f0ab26defc71'::uuid, '6073568b-fb96-4fc1-8dcc-c86b0ca783d0'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 618181.8182::numeric),
('6590712a-11f9-4b72-bda8-90ca6c85cf1b'::uuid, '62d05c7e-ee22-4c65-9eb2-50439d2913e5'::uuid, 'GLOBAL', NULL, 1040000::numeric, 0::numeric),
('42e0bc16-eca5-41b3-b4ee-39af30761244'::uuid, '62d05c7e-ee22-4c65-9eb2-50439d2913e5'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1040000::numeric),
('444f5f01-885f-45b3-966c-f9cb3f6f011f'::uuid, '635b43bf-79b4-4463-a32a-3f97ac24a998'::uuid, 'GLOBAL', NULL, 60000::numeric, 0::numeric),
('094bdf62-10e9-45de-a1d7-fe1f9ef7dac5'::uuid, '635b43bf-79b4-4463-a32a-3f97ac24a998'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 60000::numeric),
('606ae2b3-13cb-4a07-b96b-1ad9e50f2364'::uuid, '64f681bb-78f9-4db9-9f66-4c49c6d92a09'::uuid, 'GLOBAL', NULL, 454545.4545::numeric, 0::numeric),
('bbf88d48-5ad0-4239-ae6f-82e40d8e1dda'::uuid, '64f681bb-78f9-4db9-9f66-4c49c6d92a09'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 454545.4545::numeric),
('10c5ad78-520b-41fb-a560-d8d383635b70'::uuid, '65225afc-6d56-443c-8212-b6638986bb72'::uuid, 'GLOBAL', NULL, 46104230.76923076::numeric, 0::numeric),
('bd153622-610a-4662-a88e-52dc5383d03a'::uuid, '65225afc-6d56-443c-8212-b6638986bb72'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 46104230.76923076::numeric),
('090dd4c2-f247-4bea-a48a-7d4f21b90116'::uuid, '7980445a-8f6e-48ca-b971-ef00d427f668'::uuid, 'GLOBAL', NULL, 1040000::numeric, 0::numeric),
('78d5eb93-452a-4c6f-bc90-7d2fe35d446c'::uuid, '7980445a-8f6e-48ca-b971-ef00d427f668'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1040000::numeric),
('7251240c-4145-4849-8fde-968805545af0'::uuid, '81d6369e-d00d-426e-af59-97d06482dcde'::uuid, 'GLOBAL', NULL, 260000::numeric, 0::numeric),
('453037f1-b187-4c9c-a1a0-7f5e25f4a21a'::uuid, '81d6369e-d00d-426e-af59-97d06482dcde'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 260000::numeric),
('790347f2-469c-41d2-935d-d6cf8be3ae6d'::uuid, '81f7e233-4908-4cf9-ac03-65c865a6b166'::uuid, 'GLOBAL', NULL, 520000::numeric, 0::numeric),
('6553fe0d-a26e-4b66-906b-df8da75466d2'::uuid, '81f7e233-4908-4cf9-ac03-65c865a6b166'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 520000::numeric),
('9d34b2f9-83d2-4282-95d6-376ae7210959'::uuid, '91aa2c53-2256-4805-9433-8030bdcbe83a'::uuid, 'GLOBAL', NULL, 42465000::numeric, NULL),
('b31e786b-d591-48a9-a118-7e72e0b99218'::uuid, '91aa2c53-2256-4805-9433-8030bdcbe83a'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 42465000::numeric),
('a7ce49ad-4529-4c40-a22b-331fb4c9dae7'::uuid, '91cd1430-c3ea-405a-bbc2-e780482b0f52'::uuid, 'GLOBAL', NULL, 325000::numeric, 0::numeric),
('6c56253d-382e-4a06-8f28-3a030ef19355'::uuid, '91cd1430-c3ea-405a-bbc2-e780482b0f52'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 325000::numeric),
('b40fd448-8828-4082-8a50-76d48a2cb94b'::uuid, '946341d3-2ab0-4591-b9c0-77088090a154'::uuid, 'GLOBAL', NULL, 42627403.84615384::numeric, 0::numeric),
('915d6fe4-3057-40c3-9dcd-084b40e105d5'::uuid, '946341d3-2ab0-4591-b9c0-77088090a154'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 42627403.84615384::numeric),
('74d6d9c1-e3b7-44f4-a3f4-87a2cf423fe9'::uuid, '9f66cf1e-389c-46f2-8e37-b7ecb9f9b607'::uuid, 'GLOBAL', NULL, 250000::numeric, 0::numeric),
('d5a93525-1530-4e2f-8f6a-8b9bfe9de783'::uuid, '9f66cf1e-389c-46f2-8e37-b7ecb9f9b607'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 250000::numeric),
('acaff086-0f52-4e27-8170-c040553fcc45'::uuid, 'a3f8af9b-97dc-44be-8eb2-ecf651eceae4'::uuid, 'GLOBAL', NULL, 9750000::numeric, 0::numeric),
('921ba032-e4b0-4050-b339-031d526376ee'::uuid, 'a3f8af9b-97dc-44be-8eb2-ecf651eceae4'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 9750000::numeric),
('eab660e2-d032-4dd7-98b1-916cbdc16293'::uuid, 'a4ccd271-2456-4a2f-9a2a-41c93012802a'::uuid, 'GLOBAL', NULL, 325000::numeric, 0::numeric),
('26285eaa-c872-4813-abfc-9ae07aa0ec23'::uuid, 'a4ccd271-2456-4a2f-9a2a-41c93012802a'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 325000::numeric),
('5bed7de6-f5ff-43d8-885d-b80fcfb9d0eb'::uuid, 'a7e4710b-95e3-487a-8294-56548a793802'::uuid, 'GLOBAL', NULL, 520000::numeric, 0::numeric),
('2291754d-b135-42c9-8c60-d89f8dd9e3d0'::uuid, 'a7e4710b-95e3-487a-8294-56548a793802'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 520000::numeric),
('e5e395a2-023b-4e32-a9d9-d49974b0cee7'::uuid, 'acc9e458-c106-48b6-a092-f9e95e85ef64'::uuid, 'GLOBAL', NULL, 97410000.00000001::numeric, NULL),
('43537708-656e-41fe-ab6d-b5fe7dd87401'::uuid, 'acc9e458-c106-48b6-a092-f9e95e85ef64'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 97410000.00000001::numeric),
('90042924-e78e-4dbc-931e-537977568244'::uuid, 'b3e2870b-8cfb-48fa-b6ba-de99412e9f35'::uuid, 'GLOBAL', NULL, 2100000::numeric, 0::numeric),
('22005de6-cd86-48f4-9495-89faea39e8f1'::uuid, 'b3e2870b-8cfb-48fa-b6ba-de99412e9f35'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 2100000::numeric),
('fc95bc5a-c283-4b1d-8647-04305493f871'::uuid, 'b3e4d8dd-e997-4079-871e-0d0938b18829'::uuid, 'GLOBAL', NULL, 61281057.692307696::numeric, NULL),
('7b070895-f5ef-4b0d-8425-ec92a957d627'::uuid, 'b3e4d8dd-e997-4079-871e-0d0938b18829'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 61281057.692307696::numeric),
('0cff7a83-3e3d-41ab-a48e-30dc236ff4ac'::uuid, 'b4ba6dd9-34d3-4c37-9f28-3cca7a39d56e'::uuid, 'GLOBAL', NULL, 171428.5714::numeric, 0::numeric),
('3e771c17-54f2-4f5b-8e68-3e5a7200d348'::uuid, 'b4ba6dd9-34d3-4c37-9f28-3cca7a39d56e'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 171428.5714::numeric),
('21e6c443-bacd-401c-91de-edcd35a70a7a'::uuid, 'b62f5280-7bb3-4c99-8cb4-120da67e9d7f'::uuid, 'GLOBAL', NULL, 160000::numeric, 0::numeric),
('4d260012-8e96-4678-871a-56cf86873f01'::uuid, 'b62f5280-7bb3-4c99-8cb4-120da67e9d7f'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 160000::numeric),
('11b76387-f325-4302-bf58-0c386b2fc634'::uuid, 'b6ab596a-a796-4a21-9250-2b91c89b722d'::uuid, 'GLOBAL', NULL, 100000::numeric, 0::numeric),
('2c68a3d6-e735-4039-8c92-3babcfd44af2'::uuid, 'b6ab596a-a796-4a21-9250-2b91c89b722d'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 100000::numeric),
('86f2595b-d933-46f0-9c46-5472663df562'::uuid, 'b6c3f81c-471b-4d5a-8c2d-10b662090713'::uuid, 'GLOBAL', NULL, 85714.28571::numeric, 0::numeric),
('b7a59a44-0f0c-4586-927d-18038d45148c'::uuid, 'b6c3f81c-471b-4d5a-8c2d-10b662090713'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 85714.28571::numeric),
('da31ba06-e20d-4d06-aacc-227c473c7f0c'::uuid, 'bcb682ee-35be-4d21-8663-4a693aba2e51'::uuid, 'GLOBAL', NULL, 383333.3333::numeric, 0::numeric),
('d13d0061-928e-4e29-b055-b47ab0d1146b'::uuid, 'bcb682ee-35be-4d21-8663-4a693aba2e51'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 383333.3333::numeric),
('3ac784ee-c1e2-43cf-a33a-5aa4723d782b'::uuid, 'bf77f7b7-a168-4eed-a127-c8a50c99ec8b'::uuid, 'GLOBAL', NULL, 514285.7143::numeric, 0::numeric),
('ff96c06e-f8ee-43c2-9ad1-6deb0f23b8f0'::uuid, 'bf77f7b7-a168-4eed-a127-c8a50c99ec8b'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 514285.7143::numeric),
('4dabafce-0628-4529-8904-2567ffaf456d'::uuid, 'c19deee8-7663-44df-a77a-639a5c4b49f8'::uuid, 'GLOBAL', NULL, 390000::numeric, 0::numeric),
('27cab56f-0482-49c5-8e0d-d20db6629bc0'::uuid, 'c19deee8-7663-44df-a77a-639a5c4b49f8'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 390000::numeric),
('e865895f-4faf-43e5-9fc8-ba307e62f72b'::uuid, 'c6e526a8-b4cc-4595-b9d8-9631e4df2834'::uuid, 'GLOBAL', NULL, 320000::numeric, 0::numeric),
('9a55245e-67db-43f3-b4b6-6a5882e52ccf'::uuid, 'c6e526a8-b4cc-4595-b9d8-9631e4df2834'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 320000::numeric),
('e9485bd1-6bbb-4610-a2bb-aa0cfae78a8f'::uuid, 'c6f50cb3-5b15-4b43-a7e5-47aa38c28308'::uuid, 'GLOBAL', NULL, 300000::numeric, 0::numeric),
('11887c7d-f923-4f1c-83e1-b6ea6cf0efc4'::uuid, 'c6f50cb3-5b15-4b43-a7e5-47aa38c28308'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 300000::numeric),
('ed05eded-0542-483a-a6db-800dc1e8cd24'::uuid, 'c986af8f-b123-44f1-a0aa-5322ab279e09'::uuid, 'GLOBAL', NULL, 1560000::numeric, 0::numeric),
('8a04fe1a-b42a-4a60-982e-58978ed0984d'::uuid, 'c986af8f-b123-44f1-a0aa-5322ab279e09'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1560000::numeric),
('52912d32-7601-4c95-ae7a-16d24fc0f04d'::uuid, 'ccf9a41c-cac3-451f-bb17-e74ba0b694ca'::uuid, 'GLOBAL', NULL, 325000::numeric, 0::numeric),
('c725558e-f61f-480b-ac1c-3dc26497a952'::uuid, 'ccf9a41c-cac3-451f-bb17-e74ba0b694ca'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 325000::numeric),
('0dd08e6e-0811-4278-8c88-fe7b1e5b9308'::uuid, 'd05f2436-8c2e-40f2-9215-3f2f45e7665c'::uuid, 'GLOBAL', NULL, 1625000::numeric, 0::numeric),
('a539ca22-df8c-40bc-bbed-db306d3e84b5'::uuid, 'd05f2436-8c2e-40f2-9215-3f2f45e7665c'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1625000::numeric),
('5baf0ac8-e979-47ae-8e8b-6290a0e0f077'::uuid, 'd10fc7c0-e1b7-4c2b-a532-03ddc8bca915'::uuid, 'GLOBAL', NULL, 171428.57142::numeric, 0::numeric),
('4c71ff5a-9e8d-4285-ab37-7bd419cdc21a'::uuid, 'd10fc7c0-e1b7-4c2b-a532-03ddc8bca915'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 171428.57142::numeric),
('f0be8b71-0a12-4dd4-9c9b-12bb94f7cbd7'::uuid, 'd48bd10d-a437-4d4a-b943-8572f26469fb'::uuid, 'GLOBAL', NULL, 1400000::numeric, 0::numeric),
('11cf9edc-390b-448f-8770-08b14970e16a'::uuid, 'd48bd10d-a437-4d4a-b943-8572f26469fb'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1400000::numeric),
('48bf7ea0-2990-4321-964b-2729a6994770'::uuid, 'daa8e630-3bdf-4ea2-a886-d872c990b4f3'::uuid, 'GLOBAL', NULL, 2600000::numeric, 0::numeric),
('c70fb729-c93c-4eae-8aab-e533718b3dea'::uuid, 'daa8e630-3bdf-4ea2-a886-d872c990b4f3'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 2600000::numeric),
('85fa6131-960f-489e-904d-9ab2a1a9408a'::uuid, 'dcceebfc-c02d-4ddb-bca9-0935e44aceaa'::uuid, 'GLOBAL', NULL, 58803076.92307693::numeric, NULL),
('8bbad9b0-ddbe-4172-9385-d2daa8efa287'::uuid, 'dcceebfc-c02d-4ddb-bca9-0935e44aceaa'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 58803076.92307693::numeric),
('c94ff8d4-1c1f-4866-b6e7-80f5326097ef'::uuid, 'e15475c0-558f-46c5-b474-6f9754d5c476'::uuid, 'GLOBAL', NULL, 40620000::numeric, NULL),
('6fcd8f4b-b86a-4e51-bc6d-2671bcbe413b'::uuid, 'e15475c0-558f-46c5-b474-6f9754d5c476'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 40620000::numeric),
('c51ddc4e-f1ce-4b38-b333-fc2a73007a0e'::uuid, 'e9a255d5-0e30-45e3-93a5-babbc9ca5748'::uuid, 'GLOBAL', NULL, 11651666.666666668::numeric, NULL),
('63102ae0-fbfc-4a03-9465-cad79ec62f3a'::uuid, 'e9a255d5-0e30-45e3-93a5-babbc9ca5748'::uuid, 'KING', 'BAYAR KE GLOBAL', NULL, 11651666.666666668::numeric),
('f03e4388-1163-4df2-bb25-d1fc3687ff30'::uuid, 'eb781f0c-3a80-40dc-8f11-9bf37d566f61'::uuid, 'GLOBAL', NULL, 560000::numeric, 0::numeric),
('fb72799e-e788-4e9b-aa7e-5a0ea3b5ff68'::uuid, 'eb781f0c-3a80-40dc-8f11-9bf37d566f61'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 560000::numeric),
('7c7dee22-2a6c-4ea0-bd0a-169280ea041e'::uuid, 'eb840a66-8d50-4aa8-bdc5-c506f68e9b11'::uuid, 'GLOBAL', NULL, 325000::numeric, 0::numeric),
('e99dda81-0b58-4b1a-ab74-d68a005269e2'::uuid, 'eb840a66-8d50-4aa8-bdc5-c506f68e9b11'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 325000::numeric),
('6f2bc79a-67bc-4ed1-b8e3-b3040f1a1231'::uuid, 'ebdcfd22-8b94-430b-8779-a75795447a7a'::uuid, 'GLOBAL', NULL, 171428.57142::numeric, 0::numeric),
('b948a0fd-1839-4550-8bd9-b6e1339e30d7'::uuid, 'ebdcfd22-8b94-430b-8779-a75795447a7a'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 171428.57142::numeric),
('f743adf9-5a6a-4abf-bbfa-3bc32a0cf227'::uuid, 'eedf4dac-c49e-4cfb-a425-fc5d08ac5293'::uuid, 'GLOBAL', NULL, 1818181.8182::numeric, 0::numeric),
('c5cf01c7-19cb-4dea-84a5-cb24dfaf287a'::uuid, 'eedf4dac-c49e-4cfb-a425-fc5d08ac5293'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1818181.8182::numeric),
('cb7c76d7-be43-43f1-b91c-d1295f9882b6'::uuid, 'fc13ca63-6c5f-4ffb-b8fb-4a89c5bced50'::uuid, 'GLOBAL', NULL, 1625000::numeric, 0::numeric),
('164b3fe6-5185-49c0-9312-5a64bf2bbaf4'::uuid, 'fc13ca63-6c5f-4ffb-b8fb-4a89c5bced50'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 1625000::numeric),
('34062125-ee60-4392-9a8a-1d3baf82ae8a'::uuid, 'ff4714fb-7701-443d-9de3-4e4acc45e93f'::uuid, 'GLOBAL', NULL, 72000::numeric, 0::numeric),
('5664cf86-9b08-4a0a-860d-bf158d05ce80'::uuid, 'ff4714fb-7701-443d-9de3-4e4acc45e93f'::uuid, 'KING', 'BAYAR KE GLOBAL', 0::numeric, 72000::numeric);

CREATE TEMP TABLE _matrix_hpp_76_deltas ON COMMIT DROP AS
SELECT so_id, SUM(old_beli_global - old_beli_global / pack_multiplier) AS amount_delta
FROM _matrix_hpp_76_items
GROUP BY so_id;

DO $$
DECLARE
    v_old_items integer;
    v_new_items integer;
    v_old_transactions integer;
    v_new_transactions integer;
    v_matrix_products integer;
    v_affected_orders integer;
    v_paired_orders integer;
    v_unsettled_marketplace_orders integer;
    v_bad_orders integer;
    v_changed integer;
BEGIN
    SELECT COUNT(DISTINCT i.product_code) INTO v_matrix_products
    FROM _matrix_hpp_76_items i
    JOIN public.product_units pu
      ON pu.product_code = i.product_code
     AND pu.unit_name = 'PACK'
     AND pu.multiplier = i.pack_multiplier;

    IF v_matrix_products <> 13 OR (SELECT COUNT(DISTINCT product_code) FROM _matrix_hpp_76_items) <> 13 THEN
        RAISE EXCEPTION 'PACK matrix changed since audit; stop and re-audit.';
    END IF;

    SELECT COUNT(*) INTO v_old_items
    FROM _matrix_hpp_76_items i
    JOIN public.sales_items si ON si.id = i.id
    JOIN public.products p ON p.product_code = i.product_code
    JOIN public.sales_orders so ON so.id = i.so_id
    JOIN public.product_units pu
      ON pu.product_code = i.product_code
     AND pu.unit_name = 'PACK'
     AND pu.multiplier = i.pack_multiplier
    WHERE si.so_id = i.so_id
      AND si.product_code = i.product_code
      AND si.unit = 'PCS'
      AND COALESCE(si.unit_multiplier, 1) = 1
      AND ABS(si.hpp_price - i.old_hpp) < 0.000001
      AND ABS(si.beli_global - i.old_beli_global) < 0.01
      AND si.hpp_price > p.price_polos * 5
      AND COALESCE(si.beli_gudang, 0) = 0
      AND p.workshop_code = 'GLOBAL'
      AND si.status <> 'BATAL'
      AND so.payment_status = 'LUNAS';

    SELECT COUNT(*) INTO v_new_items
    FROM _matrix_hpp_76_items i
    JOIN public.sales_items si ON si.id = i.id
    WHERE si.so_id = i.so_id
      AND si.product_code = i.product_code
      AND si.unit = 'PCS'
      AND COALESCE(si.unit_multiplier, 1) = 1
      AND ABS(si.hpp_price - i.old_hpp / i.pack_multiplier) < 0.000001
      AND ABS(si.beli_global - i.old_beli_global / i.pack_multiplier) < 0.01
      AND COALESCE(si.beli_gudang, 0) = 0
      AND si.status <> 'BATAL';

    SELECT COUNT(*) INTO v_old_transactions
    FROM _matrix_hpp_76_transactions snap
    JOIN public.transactions t ON t.id = snap.id
    WHERE t.so_id = snap.so_id
      AND t.payment_method = 'Virtual'
      AND t.workshop_code = snap.workshop_code
      AND t.reference IS NOT DISTINCT FROM snap.reference
      AND ABS(COALESCE(t.amount_in, 0) - COALESCE(snap.old_amount_in, 0)) < 0.01
      AND ABS(COALESCE(t.amount_out, 0) - COALESCE(snap.old_amount_out, 0)) < 0.01;

    SELECT COUNT(*) INTO v_new_transactions
    FROM _matrix_hpp_76_transactions snap
    JOIN _matrix_hpp_76_deltas d ON d.so_id = snap.so_id
    JOIN public.transactions t ON t.id = snap.id
    WHERE t.so_id = snap.so_id
      AND t.payment_method = 'Virtual'
      AND t.workshop_code = snap.workshop_code
      AND t.reference IS NOT DISTINCT FROM snap.reference
      AND ABS(COALESCE(t.amount_in, 0) -
          CASE WHEN snap.workshop_code = 'GLOBAL' THEN COALESCE(snap.old_amount_in, 0) - d.amount_delta ELSE COALESCE(snap.old_amount_in, 0) END) < 0.01
      AND ABS(COALESCE(t.amount_out, 0) -
          CASE WHEN snap.workshop_code = 'KING' THEN COALESCE(snap.old_amount_out, 0) - d.amount_delta ELSE COALESCE(snap.old_amount_out, 0) END) < 0.01;

    SELECT COUNT(*) INTO v_affected_orders FROM _matrix_hpp_76_deltas;

    SELECT COUNT(DISTINCT so_id) INTO v_paired_orders
    FROM _matrix_hpp_76_transactions;

    SELECT COUNT(*) INTO v_unsettled_marketplace_orders
    FROM _matrix_hpp_76_deltas d
    JOIN public.sales_orders so ON so.id = d.so_id
    WHERE NOT EXISTS (
        SELECT 1 FROM _matrix_hpp_76_transactions snap WHERE snap.so_id = d.so_id
    )
      AND COALESCE(so.marketplace_receipt, '') <> ''
      AND COALESCE(so.marketplace_settlement_status, 'PENDING') = 'PENDING';

    SELECT COUNT(*) INTO v_bad_orders
    FROM _matrix_hpp_76_deltas d
    LEFT JOIN (
        SELECT so_id,
               COUNT(*) FILTER (WHERE workshop_code = 'GLOBAL' AND old_amount_in > 0) AS global_rows,
               COUNT(*) FILTER (WHERE workshop_code = 'KING' AND reference = 'BAYAR KE GLOBAL' AND old_amount_out > 0) AS king_rows
        FROM _matrix_hpp_76_transactions
        GROUP BY so_id
    ) pairs ON pairs.so_id = d.so_id
    LEFT JOIN public.sales_orders so ON so.id = d.so_id
    WHERE NOT (
        (COALESCE(pairs.global_rows, 0) = 1 AND COALESCE(pairs.king_rows, 0) = 1)
        OR (COALESCE(pairs.global_rows, 0) = 0 AND COALESCE(pairs.king_rows, 0) = 0
            AND COALESCE(so.marketplace_receipt, '') <> ''
            AND COALESCE(so.marketplace_settlement_status, 'PENDING') = 'PENDING')
    );

    IF v_old_items = 145 AND v_old_transactions = 116
       AND v_affected_orders = 108 AND v_paired_orders = 58
       AND v_unsettled_marketplace_orders = 50 AND v_bad_orders = 0 THEN
        UPDATE public.transactions t
        SET amount_in = CASE WHEN snap.workshop_code = 'GLOBAL' THEN snap.old_amount_in - d.amount_delta ELSE t.amount_in END,
            amount_out = CASE WHEN snap.workshop_code = 'KING' THEN snap.old_amount_out - d.amount_delta ELSE t.amount_out END
        FROM _matrix_hpp_76_transactions snap
        JOIN _matrix_hpp_76_deltas d ON d.so_id = snap.so_id
        WHERE t.id = snap.id
          AND t.so_id = snap.so_id
          AND t.payment_method = 'Virtual';

        GET DIAGNOSTICS v_changed = ROW_COUNT;
        IF v_changed <> 116 THEN
            RAISE EXCEPTION 'Expected 116 paired Virtual ledger rows; changed %.', v_changed;
        END IF;

        UPDATE public.sales_items si
        SET hpp_price = i.old_hpp / i.pack_multiplier,
            beli_global = i.old_beli_global / i.pack_multiplier
        FROM _matrix_hpp_76_items i
        WHERE si.id = i.id;

        GET DIAGNOSTICS v_changed = ROW_COUNT;
        IF v_changed <> 145 THEN
            RAISE EXCEPTION 'Expected 145 audited sales snapshots; changed %.', v_changed;
        END IF;
    ELSIF v_old_items = 0 AND v_new_items = 145
       AND v_old_transactions = 0 AND v_new_transactions = 116 THEN
        RAISE NOTICE 'Matrix HPP correction already applied; no changes made.';
    ELSE
        RAISE EXCEPTION 'Unexpected matrix HPP or Virtual ledger state; stop and re-audit (items old/new %, %, transactions old/new %, %).',
            v_old_items, v_new_items, v_old_transactions, v_new_transactions;
    END IF;
END
$$;

SELECT product_code, COUNT(*) AS corrected_lines,
       ROUND(SUM(hpp_price * qty)::numeric, 2) AS corrected_hpp_basis,
       ROUND(SUM(beli_global)::numeric, 2) AS corrected_beli_global
FROM public.sales_items
WHERE id IN (SELECT id FROM _matrix_hpp_76_items)
GROUP BY product_code
ORDER BY product_code;

COMMIT;
