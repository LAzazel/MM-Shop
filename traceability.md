# Матриця трасування (Requirements ↔ Use Cases)

| R_ID | Короткий опис | Пов'язані UC (назва) | Статус | Зауваження / обґрунтування |
|---|---|---:|:---:|---|
| R1 | Керування товарами (CRUD) | Manage Products / Manage Products | SATISFIED | |
| R2 | Керування запасами, перевірка кількості | Adjust Stock; Manage Inventory; Check Inventory | SATISFIED | |
| R3 | Керування клієнтами та адресами | Manage Customers; Manage Addresses | SATISFIED | |
| R4 | Оформлення замовлення, позиції замовлення | Place Order; Quick Checkout; Generate Invoice | SATISFIED | |
| R5 | Платежі та валідація платежів | Validate Payment → Payment Service | UNSATISFIED | UC описує базову взаємодію з `Payment Service`, але не деталізує ідемпотентність, трекінг спроб транзакцій, повторні спроби, таймаути та часткові повернення. Потребує додаткового UC або розширення існуючого з acceptance criteria. |
| R6 | Відстеження відправлень | Track Shipment; Update Shipment Status → Shipping Service | SATISFIED | |
| R7 | Повернення та позиції повернення | Request Refund; Process Refund Items | SATISFIED | |
| R8 | Wishlists та відгуки | Add to Wishlist; Leave Review; View Product Details | SATISFIED | |
| R9 | Аутентифікація/реєстрація | Register; Login → Auth Service | SATISFIED | Функціональні UC присутні; див. RNF1 щодо безпеки паролів. |

## Нефункціональні вимоги

| R_ID | Короткий опис | Пов'язані UC (назва) | Статус | Зауваження / обґрунтування |
|---|---|---:|:---:|---|
| RNF1 | Безпека зберігання паролів (хешування з сіллю) | Register; Login; Secure Password Storage | UNSATISFIED | UC включає `Secure Password Storage` але не містить технічних acceptance criteria (алгоритм, параметри, перевірки). Потрібно додати технічний UC/опис. |
| RNF2 | Цілісність даних (FK, CHECK-обмеження, транзакції) | Manage Products; Place Order; Manage Inventory | UNSATISFIED | Схема має FK і CHECK-обмеження, але UC не описують використання транзакцій/rollback для критичних сценаріїв. |
| RNF3 | Продуктивність: час відповіді запитів каталогу \< 300ms | Browse Products; View Product Details; Performance & SLA Tests | UNSATISFIED | Відсутні acceptance criteria та окремі UC для тестів/SLAs. |
| RNF4 | Резервне копіювання та керування міграціями схеми | Backup & Migrations | UNSATISFIED | Відсутній операційний UC або опис процесу бекапів/міграцій у поточних UC. |
| RNF5 | Логи і моніторинг помилок для критичних процесів | Place Order; Validate Payment; Track Shipment; Logging & Monitoring | UNSATISFIED | UC пов'язані з логуванням, але не описують формат логів, retention, алерти, і не передбачено централізоване рішення. |