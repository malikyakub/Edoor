"use client";
import * as React from "react";
import { cn } from "@/lib/utils";
import { useMotionTemplate, useMotionValue, motion } from "motion/react";

export interface InputProps extends React.InputHTMLAttributes<HTMLInputElement> {
  error?: string;
  errorMessage?: string;
}

const Input = React.forwardRef<HTMLInputElement, InputProps>(
  ({ className, type, error, errorMessage, ...props }, ref) => {
    const radius = 100; // change this to increase the rdaius of the hover effect
    const [visible, setVisible] = React.useState(false);
    const hasError = !!error || !!errorMessage;

    const mouseX = useMotionValue(0);
    const mouseY = useMotionValue(0);

    function handleMouseMove({
      currentTarget,
      clientX,
      clientY,
    }: React.MouseEvent<HTMLDivElement>) {
      const { left, top } = currentTarget.getBoundingClientRect();

      mouseX.set(clientX - left);
      mouseY.set(clientY - top);
    }
    return (
      <div className="w-full">
        <motion.div
          style={{
            background: useMotionTemplate`
          radial-gradient(
            ${visible && !hasError ? radius + "px" : "0px"} circle at ${mouseX}px ${mouseY}px,
            ${hasError ? "#ef4444" : "#3b82f6"},
            transparent 80%
          )
        `,
          }}
          onMouseMove={handleMouseMove}
          onMouseEnter={() => setVisible(true)}
          onMouseLeave={() => setVisible(false)}
          className={cn(
            "group/input rounded-lg p-[2px] transition duration-300",
            hasError && "border border-red-500"
          )}
        >
          <input
            type={type}
            className={cn(
              `shadow-input dark:placeholder-text-neutral-600 flex h-10 w-full rounded-md border-none bg-gray-50 px-3 py-2 text-sm text-black transition duration-400 group-hover/input:shadow-none file:border-0 file:bg-transparent file:text-sm file:font-medium placeholder:text-neutral-400 focus-visible:ring-[2px] focus-visible:outline-none disabled:cursor-not-allowed disabled:opacity-50 dark:bg-zinc-800 dark:text-white dark:shadow-[0px_0px_1px_1px_#404040] disabled:cursor-not-allowed disabled:opacity-50`,
              hasError
                ? "focus-visible:ring-red-500 dark:focus-visible:ring-red-500 border-red-500"
                : "focus-visible:ring-neutral-400 dark:focus-visible:ring-neutral-600",
              className,
            )}
            ref={ref}
            {...props}
          />
        </motion.div>
        {hasError && (
          <p className="mt-1 text-sm text-red-500 dark:text-red-400">
            {errorMessage || error}
          </p>
        )}
      </div>
    );
  },
);
Input.displayName = "Input";

export { Input };
