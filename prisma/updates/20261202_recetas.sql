-- Recetas: utensilios, variantes, historial de versiones y preferencias para la IA.
-- Actualización NO destructiva: solo añade columnas opcionales y una tabla nueva.
-- No borra ni modifica datos. Se puede ejecutar más de una vez.
-- Requiere haber aplicado antes 20261126_menus_recetas.sql (npm run db:menus).
BEGIN;

ALTER TABLE "Recipe" ADD COLUMN IF NOT EXISTS "utensils" TEXT[];
ALTER TABLE "Recipe" ADD COLUMN IF NOT EXISTS "variant_of_id" TEXT;
ALTER TABLE "Recipe" ADD COLUMN IF NOT EXISTS "variant_label" TEXT;
CREATE INDEX IF NOT EXISTS "Recipe_variant_of_id_idx" ON "Recipe"("variant_of_id");

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'Recipe_variant_of_id_fkey') THEN
    ALTER TABLE "Recipe" ADD CONSTRAINT "Recipe_variant_of_id_fkey"
      FOREIGN KEY ("variant_of_id") REFERENCES "Recipe"("id") ON DELETE SET NULL ON UPDATE CASCADE;
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS "RecipeVersion" (
  "id" TEXT NOT NULL,
  "recipe_id" TEXT NOT NULL,
  "number" INTEGER NOT NULL,
  "data" JSONB NOT NULL,
  "summary" TEXT,
  "created_by_user_id" TEXT,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "RecipeVersion_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "RecipeVersion_recipe_id_fkey" FOREIGN KEY ("recipe_id") REFERENCES "Recipe"("id") ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE UNIQUE INDEX IF NOT EXISTS "RecipeVersion_recipe_id_number_key" ON "RecipeVersion"("recipe_id", "number");

-- Preferencias del hogar para pedir el menú a una IA.
ALTER TABLE "Home" ADD COLUMN IF NOT EXISTS "menu_preferences" TEXT;

COMMIT;

-- Para deshacer (borra utensilios, variantes e historial guardados):
-- BEGIN;
-- DROP TABLE IF EXISTS "RecipeVersion";
-- ALTER TABLE "Recipe" DROP CONSTRAINT IF EXISTS "Recipe_variant_of_id_fkey";
-- DROP INDEX IF EXISTS "Recipe_variant_of_id_idx";
-- ALTER TABLE "Recipe" DROP COLUMN IF EXISTS "variant_label", DROP COLUMN IF EXISTS "variant_of_id", DROP COLUMN IF EXISTS "utensils";
-- ALTER TABLE "Home" DROP COLUMN IF EXISTS "menu_preferences";
-- COMMIT;
