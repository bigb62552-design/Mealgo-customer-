-- Migration 004: catalogue query indexes
-- Apply after migrations 001-003.

-- Supports the common branch availability filter and newest-first catalogue sort.
CREATE INDEX idx_meals_branch_available_created
  ON meals(branch_id, is_available, created_at DESC);

-- Supports category-filtered catalogue queries without scanning all meals.
CREATE INDEX idx_meals_category_available_created
  ON meals(category_id, is_available, created_at DESC)
  WHERE category_id IS NOT NULL;

-- Supports open-branch catalogue filtering and branch-to-merchant joins.
CREATE INDEX idx_branches_merchant_open
  ON merchant_branches(merchant_id, is_open);
