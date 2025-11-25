# Requirements

## Functional Requirements
- R1: Керування товарами (Admin) (create/read/update/delete) — `Manage Products`, `Manage Categories`.
- R2: Керування запасами та перевірка кількості (Admin) — `Manage Inventory`, `Adjust Stock`, `Check Inventory`; перевірка на невідʼємність кількості.
- R3: Керування клієнтами та адресами — (Admin) `Manage Customers`; (керування адресами поки на рівні БД, без окремого UC).
- R4: Оформлення замовлення (Registered User) — `Place Order`, `Quick Checkout`, `Add Shipping Info`, `Generate Invoice`, `View Order History`, `View / Download Invoice`.
- R5: Платежі та валідація платежів — `Validate Payment`, `Handle Payment Retries & Idempotency`, `Record Payment Attempt`. Acceptance criteria: підтримка ідемпотентних запитів (idempotency key), логування спроб платежів, обробка повторних спроб і часткових повернень.
- R6: Відстеження відправлень — `Track Shipment`, `Update Shipment Status`.
- R7: Повернення та позиції повернення (Registered User)  — `Request Refund`, `Process Refund Items`, `Cancel Order`.
- R8: Списки бажань та відгуки (Registered User) — `Add to Wishlist`, `Leave Review`, `View Product Details`;.
- R9: Аутентифікація/реєстрація користувачів — `Register`, `Login`.

## Non-Functional Requirements
- RNF1: Безпека зберігання паролів (хешування з сіллю) — `Secure Password Storage`, `Register`, `Login`. Acceptance criteria: використання сучасного алгоритму (bcrypt/argon2), унікальна сіль на користувача або використання схеми з адаптивним хешем; тести/процедури перевірки.
- RNF2: Цілісність даних (FK, CHECK-обмеження, транзакції) — критичні UC `Place Order`, `Manage Inventory`, `Validate Payment`; використання FK/CHECK у схемі БД (`orders`, `order_items`, `payments`, `refunds`, `refund_items`, `product_inventory`). Acceptance criteria: критичні операції (оформлення замовлення, списання запасів, платежі, повернення) виконуються в транзакціях; rollback при помилках.
- RNF3: Продуктивність: час відповіді запитів каталогу \< 300ms при заданому навантаженні(1000 користувачів) — UC `Browse Products`, `View Product Details`, `Performance & SLA Tests`. Acceptance criteria: SLA для endpoint\`ів, навантажувальні тести.
- RNF4: Резервне копіювання та керування міграціями схеми — UC Backup & Migrations.
  Частота резервного копіювання:
  Повний дамп БД — раз на 24 години.
  Інкрементальні / WAL — кожні 5–15 хвилин.
  Снепшоти файлового сховища — інкрементальні щогодини; повний архів — раз на 24 години.
  Конфігурації/схеми/міграції — снепшот до і після кожної міграції.
- RNF5: Логи і моніторинг помилок для критичних процесів (оплата, відправлення) — UC `Logging & Monitoring`, `Centralized Logs & Alerts`, `Place Order`, `Validate Payment`, `Track Shipment`. Acceptance criteria: централізовані логи, алерти на помилки в платежах/відправленнях, retention policy.

