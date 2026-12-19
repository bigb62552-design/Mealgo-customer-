import { Body, ConflictException, Controller, Delete, ForbiddenException, Get, NotFoundException, Param, Patch, Post, Req, UseGuards } from '@nestjs/common';
import { IsEmail, IsIn, IsLatitude, IsLongitude, IsOptional, IsString, Matches, MaxLength } from 'class-validator';
import { AuthenticatedAccount, JwtAuthGuard } from '../auth/jwt-auth.guard';
import { DatabaseService } from '../database/database.service';

class ProfileDto {
  @IsOptional() @IsString() @MaxLength(160) fullName?: string;
  @IsOptional() @IsEmail() @MaxLength(254) email?: string;
  @IsOptional() @Matches(/^\+[1-9]\d{7,14}$/) phoneE164?: string;
  @IsOptional() @IsIn(['sw', 'en']) preferredLanguage?: string;
}
class CreateAddressDto {
  @IsString() @MaxLength(40) label!: string;
  @IsString() @MaxLength(160) recipientName!: string;
  @Matches(/^\+[1-9]\d{7,14}$/) recipientPhone!: string;
  @IsString() @MaxLength(2000) addressText!: string;
  @IsOptional() @IsString() @MaxLength(500) landmark?: string;
  @IsOptional() @IsLatitude() latitude?: number;
  @IsOptional() @IsLongitude() longitude?: number;
}
class UpdateAddressDto {
  @IsOptional() @IsString() @MaxLength(40) label?: string;
  @IsOptional() @IsString() @MaxLength(160) recipientName?: string;
  @IsOptional() @Matches(/^\+[1-9]\d{7,14}$/) recipientPhone?: string;
  @IsOptional() @IsString() @MaxLength(2000) addressText?: string;
  @IsOptional() @IsString() @MaxLength(500) landmark?: string;
  @IsOptional() @IsLatitude() latitude?: number;
  @IsOptional() @IsLongitude() longitude?: number;
}
type CustomerRequest = { user: AuthenticatedAccount };

export class CustomersService {
  constructor(private readonly db: DatabaseService) {}
  async profile(id: string) {
    const rows = await this.db.query('SELECT id, full_name AS "fullName", phone_e164 AS "phoneE164", email, preferred_language AS "preferredLanguage", created_at AS "createdAt" FROM accounts WHERE id = $1 AND role = \'customer\' AND status = \'active\'', [id]);
    if (!rows[0]) throw new NotFoundException('Active customer account not found');
    return { data: rows[0] };
  }
  async updateProfile(id: string, dto: ProfileDto) {
    if (!Object.keys(dto).length) throw new ConflictException('Provide a profile field to update');
    try {
      const rows = await this.db.query('UPDATE accounts SET full_name = COALESCE($2, full_name), email = COALESCE($3, email), phone_e164 = COALESCE($4, phone_e164), preferred_language = COALESCE($5, preferred_language) WHERE id = $1 AND role = \'customer\' AND status = \'active\' RETURNING id, full_name AS "fullName", phone_e164 AS "phoneE164", email, preferred_language AS "preferredLanguage"', [id, dto.fullName?.trim() || null, dto.email?.trim().toLowerCase() || null, dto.phoneE164 || null, dto.preferredLanguage || null]);
      if (!rows[0]) throw new NotFoundException('Active customer account not found');
      return { data: rows[0] };
    } catch (e) {
      if ((e as { code?: string }).code === '23505') throw new ConflictException('Email or phone number is already in use');
      throw e;
    }
  }
  async addresses(id: string) {
    const rows = await this.db.query('SELECT id, label, recipient_name AS "recipientName", recipient_phone AS "recipientPhone", address_text AS "addressText", landmark, latitude, longitude, is_default AS "isDefault", created_at AS "createdAt" FROM customer_addresses WHERE customer_id = $1 ORDER BY is_default DESC, created_at DESC', [id]);
    return { data: rows };
  }
  async addAddress(id: string, dto: CreateAddressDto) {
    this.coordinates(dto.latitude, dto.longitude);
    const address = await this.db.transaction(async client => {
      // Serialize address creation per customer so concurrent first inserts cannot race.
      await client.query('SELECT pg_advisory_xact_lock(hashtextextended($1, 0))', [id]);
      const result = await client.query('INSERT INTO customer_addresses (customer_id,label,recipient_name,recipient_phone,address_text,landmark,latitude,longitude,is_default) VALUES ($1,$2,$3,$4,$5,$6,$7,$8,NOT EXISTS (SELECT 1 FROM customer_addresses WHERE customer_id=$1 AND is_default=true)) RETURNING id,label,recipient_name AS "recipientName",recipient_phone AS "recipientPhone",address_text AS "addressText",landmark,latitude,longitude,is_default AS "isDefault"', [id,dto.label.trim(),dto.recipientName.trim(),dto.recipientPhone,dto.addressText.trim(),dto.landmark?.trim() || null,dto.latitude ?? null,dto.longitude ?? null]);
      return result.rows[0];
    });
    return { data: address };
  }
  async updateAddress(id: string, addressId: string, dto: UpdateAddressDto) {
    this.uuid(addressId);
    if (!Object.keys(dto).length) throw new ConflictException('Provide an address field to update');
    this.coordinates(dto.latitude, dto.longitude);
    const columns: Array<[keyof UpdateAddressDto, string]> = [['label','label'],['recipientName','recipient_name'],['recipientPhone','recipient_phone'],['addressText','address_text'],['landmark','landmark'],['latitude','latitude'],['longitude','longitude']];
    const values: unknown[] = [id,addressId];
    const sets = columns.filter(([key]) => dto[key] !== undefined).map(([key,column]) => {
      const value = dto[key]; values.push(typeof value === 'string' ? value.trim() : value);
      return column + ' = $' + values.length;
    });
    const rows = await this.db.query('UPDATE customer_addresses SET ' + sets.join(', ') + ' WHERE customer_id=$1 AND id=$2 RETURNING id,label,recipient_name AS "recipientName",recipient_phone AS "recipientPhone",address_text AS "addressText",landmark,latitude,longitude,is_default AS "isDefault"', values);
    if (!rows[0]) throw new NotFoundException('Address not found');
    return { data: rows[0] };
  }
  async defaultAddress(id: string, addressId: string) {
    this.uuid(addressId);
    const selected = await this.db.transaction(async client => {
      await client.query('SELECT pg_advisory_xact_lock(hashtextextended($1, 0))', [id]);
      await client.query('UPDATE customer_addresses SET is_default=false WHERE customer_id=$1 AND is_default=true', [id]);
      const result = await client.query('UPDATE customer_addresses SET is_default=true WHERE customer_id=$1 AND id=$2::uuid RETURNING id,label,is_default AS "isDefault"', [id,addressId]);
      if (!result.rows[0]) throw new NotFoundException('Address not found');
      return result.rows[0];
    });
    return { data: selected };
  }
  async deleteAddress(id: string, addressId: string) {
    this.uuid(addressId);
    const deleted = await this.db.transaction(async client => {
      await client.query('SELECT pg_advisory_xact_lock(hashtextextended($1, 0))', [id]);
      const result = await client.query('DELETE FROM customer_addresses WHERE customer_id=$1 AND id=$2 RETURNING id,is_default AS "isDefault"', [id,addressId]);
      if (!result.rows[0]) throw new NotFoundException('Address not found');
      if (result.rows[0].isDefault) {
        await client.query('UPDATE customer_addresses SET is_default=true WHERE id=(SELECT id FROM customer_addresses WHERE customer_id=$1 ORDER BY created_at DESC,id DESC LIMIT 1)', [id]);
      }
      return result.rows[0];
    });
    return { data: { id: deleted.id, deleted: true } };
  }
  private coordinates(lat?: number, lon?: number) {
    if ((lat === undefined) !== (lon === undefined)) throw new ConflictException('Latitude and longitude must be provided together');
  }
  private uuid(value: string) {
    if (!/^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(value)) throw new NotFoundException('Address not found');
  }
}


@Controller('customers/me')
@UseGuards(JwtAuthGuard)
export class CustomersController {
  constructor(private readonly service: CustomersService) {}
  private id(req: CustomerRequest): string {
    if (req.user.role !== 'customer') throw new ForbiddenException('Customer account required');
    return req.user.id;
  }
  @Get() profile(@Req() req: CustomerRequest) { return this.service.profile(this.id(req)); }
  @Patch() updateProfile(@Req() req: CustomerRequest, @Body() dto: ProfileDto) {
    return this.service.updateProfile(this.id(req), dto);
  }
  @Get('addresses') addresses(@Req() req: CustomerRequest) { return this.service.addresses(this.id(req)); }
  @Post('addresses') addAddress(@Req() req: CustomerRequest, @Body() dto: CreateAddressDto) {
    return this.service.addAddress(this.id(req), dto);
  }
  @Patch('addresses/:addressId') updateAddress(@Req() req: CustomerRequest, @Param('addressId') addressId: string, @Body() dto: UpdateAddressDto) {
    return this.service.updateAddress(this.id(req), addressId, dto);
  }
  @Post('addresses/:addressId/default') defaultAddress(@Req() req: CustomerRequest, @Param('addressId') addressId: string) {
    return this.service.defaultAddress(this.id(req), addressId);
  }
  @Delete('addresses/:addressId') deleteAddress(@Req() req: CustomerRequest, @Param('addressId') addressId: string) {
    return this.service.deleteAddress(this.id(req), addressId);
  }
}

import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
@Module({ imports: [AuthModule], controllers: [CustomersController], providers: [CustomersService] })
export class CustomersModule {}
