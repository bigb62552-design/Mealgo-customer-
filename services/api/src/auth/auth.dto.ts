import { IsIn, IsOptional, IsString, IsUUID, Matches, MaxLength } from 'class-validator';

export class RequestOtpDto {
  @Matches(/^\\+[1-9]\\d{7,14}$/)
  phoneE164!: string;

  @IsIn(['sign_in', 'sign_up'])
  purpose!: 'sign_in' | 'sign_up';
}

export class VerifyOtpDto {
  @IsUUID()
  challengeId!: string;

  @Matches(/^\\d{6}$/)
  code!: string;

  @IsOptional()
  @IsString()
  @MaxLength(160)
  fullName?: string;
}
