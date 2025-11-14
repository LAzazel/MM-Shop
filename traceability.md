# Матриця трасування

| R_ID | Короткий опис                             | Пов'язані UC (назва) | Статус | Зауваження / обґрунтування |
|---|-------------------------------------------|---:|:---:|--|
| R1 | Керування товарами (CRUD)                 | Manage Products; Manage Categories | SATISFIED | |
| R2 | Керування запасами, перевірка кількості   | Adjust Stock; Manage Inventory; Check Inventory | SATISFIED | |
| R3 | Керування клієнтами та адресами           | Manage Customers | PARTIAL | UC `Manage Addresses` відсутній на діаграмі, адреси поки відображені лише на рівні БД (`addresses`). Потрібно або додати UC, або звузити вимогу. |
| R4 | Оформлення замовлення, позиції замовлення | Place Order; Quick Checkout; Generate Invoice; Add Shipping Info; View Order History; View / Download Invoice | SATISFIED | |
| R5 | Платежі та валідація платежів             | Validate Payment; Handle Payment Retries & Idempotency; Record Payment Attempt | PARTIAL | Базова логіка ідемпотентності та трекінгу спроб відображена в UC, але відсутні детальні acceptance criteria (таймаути, часткові повернення, політика повторних спроб). |
| R6 | Відстеження відправлень                   | Track Shipment; Update Shipment Status | SATISFIED | |
| R7 | Повернення та позиції повернення          | Request Refund; Process Refund Items; Cancel Order | SATISFIED | |
| R8 | Wishlists та відгуки                      | Add to Wishlist; Leave Review; View Product Details | SATISFIED | |
| R9 | Аутентифікація/реєстрація                 | Register; Login | SATISFIED | Інтеграція з `Auth Service` поки імпліцитна, без окремих UC для зовнішнього сервісу. |

## Нефункціональні вимоги

| R_ID | Короткий опис | Пов'язані UC (назва) | Статус | Зауваження / обґрунтування |
|---|---|---:|:---:|---|
| RNF1 | Безпека зберігання паролів (хешування з сіллю) | Register; Login; Secure Password Storage | UNSATISFIED | UC включає `Secure Password Storage`, але не містить технічних acceptance criteria для алгоритмів, параметрів та процедур перевірки. |
| RNF2 | Цілісність даних (FK, CHECK-обмеження, транзакції) | Manage Products; Place Order; Manage Inventory | UNSATISFIED | Схема БД забезпечує FK/CHECK, але UC не описують використання транзакцій та rollback для критичних сценаріїв. |
| RNF3 | Продуктивність: час відповіді запитів каталогу \< 300ms | Browse Products; View Product Details; Performance & SLA Tests | UNSATISFIED | Є UC `Performance & SLA Tests`, але відсутні конкретні метрики та сценарії навантажувального тестування. |
| RNF4 | Резервне копіювання та керування міграціями схеми | Backup & Migrations | UNSATISFIED | UC не деталізує операційні процедури бекапів/restore та процес міграцій з відкатом. |
| RNF5 | Логи і моніторинг помилок для критичних процесів | Place Order; Validate Payment; Track Shipment; Logging & Monitoring; Centralized Logs & Alerts | UNSATISFIED | UC позначають факт логування/моніторингу, але не описують формат логів, retention, алерти та інтеграцію з централізованою системою логів. |