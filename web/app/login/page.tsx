import LoginForm from "@/components/LoginForm";
import { BackgroundBeamsWithCollision } from "@/components/ui/background-beams-with-collision";

export default function LoginPage() {
  return (
    <BackgroundBeamsWithCollision className="relative flex min-h-screen bg-zinc-50 font-sans dark:bg-black antialiased overflow-hidden items-center justify-center">
      <LoginForm />
    </BackgroundBeamsWithCollision>
  );
}
