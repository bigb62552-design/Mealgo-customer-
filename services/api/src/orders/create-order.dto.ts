import {
  ArrayMaxSize, ArrayMinSize, IsArray, IsInt, IsNotEmpty, IsOptional,
  IsString, IsUUID, Max, MaxLength, Min, ValidateNested,
} from 'class-validator';
import { Type } from 'class-transformer';

class CreateOrderItemDto {
  @IsUUID()
  mealId!: string;

  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(99)
  quantity!: number;
}

class DeliveryAddressDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(160)
  recipientName!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(24)
  recipientPhone!: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(1000)
  addressText!: string;

  @IsOptional()
  @IsString()
  @MaxLength(500)
  landmark?: string;
}

export class CreateCustomerOrderDto {
  @IsUUID()
  branchId!: string;

  @IsArray()
  @ArrayMinSize(1)
  @ArrayMaxSize(30)
  @ValidateNested({ each: true })
  @Type(() => CreateOrderItemDto)
  items!: CreateOrderItemDto[];

  @ValidateNested()
  @Type(() => DeliveryAddressDto)
  deliveryAddress!: DeliveryAddressDto;

  @IsOptional()
  @IsString()
  @MaxLength(1000)
  customerNote?: string;
}
