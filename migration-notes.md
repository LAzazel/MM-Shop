## 1. Ініціалізація
Початкова схема бази даних була завантажена з існуючої БД PostgreSQL (з Лаб. 5) за допомогою команди `npx prisma db pull`. Це створило базовий файл `schema.prisma`.

---

## 2. Міграція 1: `add-supplier-table`

**Мета:** Додати нову таблицю `Supplier` та зв'язати її з таблицею `products`.
Також на цьому етапі було виконано скидання бази (`migrate reset`) для синхронізації історії міграцій.

### Зміни в `schema.prisma`

**ДО:**
```prisma
// Моделі Supplier не існує
model products {
  product_id Int     @id @default(autoincrement())
  name       String  @unique
  // ...інші поля
}





**ПІСЛЯ:**

// Нова модель
model Supplier {
  id       Int        @id @default(autoincrement())
  name     String
  contact  String?
  products products[] // Зворотній зв'язок
}

model products {
  product_id Int     @id @default(autoincrement())
  name       String  @unique
  // ...інші поля
  
  // Додано зовнішній ключ
  supplierId Int?
  supplier   Supplier? @relation(fields: [supplierId], references: [id])
}

Згенерований SQL (фрагмент):

SQL

CREATE TABLE "Supplier" (
    "id" SERIAL NOT NULL,
    "name" TEXT NOT NULL,
    "contact" TEXT,
    CONSTRAINT "Supplier_pkey" PRIMARY KEY ("id")
);

ALTER TABLE "products" ADD COLUMN "supplierId" INTEGER;
ALTER TABLE "products" ADD CONSTRAINT "products_supplierId_fkey" FOREIGN KEY ("supplierId") REFERENCES "Supplier"("id") ON DELETE SET NULL ON UPDATE CASCADE;