"use client";
import React, { useState } from "react";
import { Label } from "@/components/ui/label";
import { Input } from "@/components/ui/input";
import { cn } from "@/lib/utils";
import Image from "next/image";
import { useAuth } from "@/lib/hooks";

export default function LoginForm() {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [emailError, setEmailError] = useState("");
  const [passwordError, setPasswordError] = useState("");
  const [isLoading, setIsLoading] = useState(false);
  const [generalError, setGeneralError] = useState("");

  const { signIn } = useAuth();

  const validateEmail = (email: string): boolean => {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  };

  const handleSubmit = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setEmailError("");
    setPasswordError("");
    setGeneralError("");
    setIsLoading(true);

    // Validate email
    if (!email) {
      setEmailError("Email is required");
      setIsLoading(false);
      return;
    }
    if (!validateEmail(email)) {
      setEmailError("Please enter a valid email address");
      setIsLoading(false);
      return;
    }

    // Validate password
    if (!password) {
      setPasswordError("Password is required");
      setIsLoading(false);
      return;
    }
    if (password.length < 6) {
      setPasswordError("Password must be at least 6 characters");
      setIsLoading(false);
      return;
    }

    // Attempt sign in
    const { data, err } = await signIn(email, password);

    if (err) {
      // Handle different error types
      const errorMessage = err.message || "An error occurred during login";

      if (errorMessage.includes("Invalid login credentials")) {
        setGeneralError("Invalid email or password. Please try again.");
      } else if (errorMessage.includes("Email not confirmed")) {
        setGeneralError("Please verify your email before signing in.");
      } else {
        setGeneralError(errorMessage);
      }
      setIsLoading(false);
    } else {
      // Success - redirect will happen in useAuth hook
      setIsLoading(false);
    }
  };

  return (
    <div className="shadow-input mx-auto w-full max-w-md rounded-none border border-neutral-200 p-4 md:rounded-2xl md:p-8 backdrop-blur-xl dark:border-white/20">
      <div className="flex items-end gap-2">
        <Image src="/Asset 2.svg" alt="Edoor Logo" width={50} height={50} />
        <div className="flex flex-col">
          <h2 className="text-xl font-bold text-neutral-800 dark:text-neutral-200">
            Welcome back to edoor
          </h2>
          <p className="mt-2 max-w-sm text-sm text-neutral-600 dark:text-neutral-300">
            Login to your account
          </p>
        </div>
      </div>

      <form className="my-8" onSubmit={handleSubmit}>
        {generalError && (
          <div className="mb-4 p-3 rounded-md bg-red-50 dark:bg-red-900/20 border border-red-200 dark:border-red-800">
            <p className="text-sm text-red-600 dark:text-red-400">
              {generalError}
            </p>
          </div>
        )}

        <LabelInputContainer className="mb-4">
          <Label htmlFor="email">Email Address</Label>
          <Input
            id="email"
            name="email"
            placeholder="projectmayhem@fc.com"
            type="email"
            value={email}
            onChange={(e) => {
              setEmail(e.target.value);
              setEmailError("");
              setGeneralError("");
            }}
            errorMessage={emailError}
            disabled={isLoading}
            required
          />
        </LabelInputContainer>
        <LabelInputContainer className="mb-4">
          <Label htmlFor="password">Password</Label>
          <Input
            id="password"
            name="password"
            placeholder="••••••••"
            type="password"
            value={password}
            onChange={(e) => {
              setPassword(e.target.value);
              setPasswordError("");
              setGeneralError("");
            }}
            errorMessage={passwordError}
            disabled={isLoading}
            required
          />
        </LabelInputContainer>

        <button
          className={cn(
            "group/btn relative block h-10 w-full rounded-md bg-linear-to-br from-black to-neutral-600 font-medium text-white shadow-[0px_1px_0px_0px_#ffffff40_inset,0px_-1px_0px_0px_#ffffff40_inset] dark:bg-zinc-800 dark:from-zinc-900 dark:to-zinc-900 dark:shadow-[0px_1px_0px_0px_#27272a_inset,0px_-1px_0px_0px_#27272a_inset] transition-opacity",
            isLoading && "opacity-50 cursor-not-allowed"
          )}
          type="submit"
          disabled={isLoading}
        >
          {isLoading ? "Logging in..." : "Login"}
          <BottomGradient />
        </button>

        <p className="text-center text-sm text-neutral-600 dark:text-neutral-300 mt-4">
          Forgot your password?{" "}
          <a href="#" className="text-blue-500 hover:text-blue-600">
            Click here
          </a>
        </p>

        <div className="my-8 h-px w-full bg-linear-to-r from-transparent via-neutral-300 to-transparent dark:via-neutral-700" />
      </form>
    </div>
  );
}

const BottomGradient = () => {
  return (
    <>
      <span className="absolute inset-x-0 -bottom-px block h-px w-full bg-linear-to-r from-transparent via-cyan-500 to-transparent opacity-0 transition duration-500 group-hover/btn:opacity-100" />
      <span className="absolute inset-x-10 -bottom-px mx-auto block h-px w-1/2 bg-linear-to-r from-transparent via-indigo-500 to-transparent opacity-0 blur-sm transition duration-500 group-hover/btn:opacity-100" />
    </>
  );
};

const LabelInputContainer = ({
  children,
  className,
}: {
  children: React.ReactNode;
  className?: string;
}) => {
  return (
    <div className={cn("flex w-full flex-col space-y-2", className)}>
      {children}
    </div>
  );
};
