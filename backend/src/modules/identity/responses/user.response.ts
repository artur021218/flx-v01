export class UserResponse {
  id: string;
  email: string;

  firstName?: string;
  lastName?: string;

  birthday?: string;
  gender?: string;

  isActive: boolean;
  isEmailVerified: boolean;

  createdAt: Date;

  constructor(user: {
    id: string;
    email: string;
    firstName: string | null;
    lastName: string | null;
    birthday: Date | null;
    gender: string | null;
    isActive: boolean;
    isEmailVerified: boolean;
    createdAt: Date;
  }) {
    this.id = user.id;
    this.email = user.email;
    this.firstName = user.firstName ?? undefined;
    this.lastName = user.lastName ?? undefined;
    this.birthday = user.birthday?.toISOString().slice(0, 10) ?? undefined;
    this.gender = user.gender ?? undefined;
    this.isActive = user.isActive;
    this.isEmailVerified = user.isEmailVerified;
    this.createdAt = user.createdAt;
  }
}