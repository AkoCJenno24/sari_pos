import { useState, type FormEvent } from "react";
import { Eye, EyeOff } from "lucide-react";
import { Alert, AlertDescription } from "@/components/ui/alert";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardHeader,
  CardTitle,
  CardDescription,
  CardContent,
} from "@/components/ui/card";
import { Field, FieldLabel, FieldError } from "@/components/ui/field";
import { Input } from "@/components/ui/input";
import {
  InputGroup,
  InputGroupInput,
  InputGroupAddon,
  InputGroupButton,
} from "@/components/ui/input-group";
import { Spinner } from "@/components/ui/spinner";
import { supabase } from "./supabase";

function message(field: HTMLInputElement) {
  if (field.name === "password")
    return field.value ? "" : "Enter your password.";
  if (!field.value.trim()) return "Enter your email address.";
  return field.validity.typeMismatch ? "Enter a valid email address." : "";
}
const connectionError =
  "Couldn’t connect. Check your internet connection and try again.";

export function Login() {
  const [visible, show] = useState(false);
  const [pending, setPending] = useState(false);
  const [failure, setFailure] = useState("");
  const [errors, setErrors] = useState({ email: "", password: "" });

  function validation(name: "email" | "password") {
    return {
      id: name,
      name,
      required: true,
      readOnly: pending,
      "aria-invalid": !!errors[name],
      "aria-describedby": errors[name] ? name + "-error" : undefined,
      onBlur: (e: FormEvent<HTMLInputElement>) => {
        const error = message(e.currentTarget);
        setErrors((old) => ({ ...old, [name]: error }));
      },
      onChange: () => {
        setFailure("");
        if (errors[name]) setErrors((old) => ({ ...old, [name]: "" }));
      },
    };
  }

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (pending) return;
    const fields = event.currentTarget.elements;
    const email = fields.namedItem("email") as HTMLInputElement;
    const password = fields.namedItem("password") as HTMLInputElement;
    const issues = { email: message(email), password: message(password) };
    setErrors(issues);
    if (issues.email || issues.password) {
      const invalid = issues.email ? email : password;
      invalid.focus();
      return;
    }
    setPending(true);
    setFailure("");
    try {
      const { error } = await supabase.auth.signInWithPassword({
        email: email.value.trim().toLowerCase(),
        password: password.value,
      });
      if (error) {
        if (error.code === "email_not_confirmed")
          setFailure("Confirm your email before signing in.");
        else if (error.status === 429)
          setFailure("Too many attempts. Wait a moment and try again.");
        else if (error.code === "invalid_credentials")
          setFailure("Incorrect email or password. Please try again.");
        else if (!error.status || error.status >= 500)
          setFailure(connectionError);
        else setFailure("Couldn’t sign in. Please try again.");
      }
    } catch {
      setFailure(connectionError);
    } finally {
      setPending(false);
    }
  }
  return (
    <Card className="shadow-sm [--card-spacing:1.5rem]">
      <CardHeader className="gap-1.5">
        <CardTitle>
          <h1 className="text-2xl font-semibold tracking-tight">
            Welcome back
          </h1>
        </CardTitle>
        <CardDescription>Sign in to your owner portal</CardDescription>
      </CardHeader>
      <CardContent>
        <form
          className="grid gap-5"
          noValidate
          onSubmit={submit}
          aria-busy={pending}
        >
          <Field data-invalid={!!errors.email}>
            <FieldLabel htmlFor="email">Email</FieldLabel>
            <Input
              {...validation("email")}
              className="h-11"
              type="email"
              autoComplete="username"
              autoCapitalize="none"
              spellCheck={false}
              placeholder="name@example.com"
            />
            {errors.email && (
              <FieldError id="email-error">{errors.email}</FieldError>
            )}
          </Field>
          <Field data-invalid={!!errors.password}>
            <FieldLabel htmlFor="password">Password</FieldLabel>
            <InputGroup className="h-11">
              <InputGroupInput
                {...validation("password")}
                type={visible ? "text" : "password"}
                autoComplete="current-password"
              />
              <InputGroupAddon align="inline-end">
                <InputGroupButton
                  size="icon-sm"
                  className="size-10"
                  aria-label={visible ? "Hide password" : "Show password"}
                  onClick={() => show(!visible)}
                >
                  {visible ? <EyeOff /> : <Eye />}
                </InputGroupButton>
              </InputGroupAddon>
            </InputGroup>
            {errors.password && (
              <FieldError id="password-error">{errors.password}</FieldError>
            )}
          </Field>
          {failure && (
            <Alert variant="destructive">
              <AlertDescription>{failure}</AlertDescription>
            </Alert>
          )}
          <Button type="submit" disabled={pending} className="mt-1 h-11 w-full bg-emerald-700 text-white hover:bg-emerald-800">
            {pending ? (
              <>
                <Spinner />
                Signing in…
              </>
            ) : (
              "Sign in"
            )}
          </Button>
        </form>
      </CardContent>
    </Card>
  );
}
