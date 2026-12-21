export type Preferences = {
  name: string;
  dark: boolean;
  filipino: boolean;
  pin: boolean;
  biometric: boolean;
  backup: number | null;
  interrupted: boolean;
};
export const defaults: Preferences = {
  name: "",
  dark: false,
  filipino: false,
  pin: false,
  biometric: false,
  backup: null,
  interrupted: false,
};
export function maskedEmail(email?: string) {
  if (!email?.includes("@")) return "Signed in";
  return email[0] + "•••" + email.slice(email.lastIndexOf("@"));
}
