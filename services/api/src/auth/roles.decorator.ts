import { SetMetadata } from '@nestjs/common';

export const REQUIRED_ROLES_KEY = 'mealgo:required-roles';
export type MealGoRole = 'customer' | 'merchant' | 'rider' | 'admin';

export const Roles = (...roles: MealGoRole[]) =>
  SetMetadata(REQUIRED_ROLES_KEY, roles);
