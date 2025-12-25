"use client";
import React, { useState, useRef, useEffect } from "react";

interface InlineEditProps {
  value: string;
  onValueChange: (newValue: string) => void;
  className?: string;
  inputClassName?: string;
}

const InlineEdit: React.FC<InlineEditProps> = ({
  value,
  onValueChange,
  className,
  inputClassName,
}) => {
  const [isEditing, setIsEditing] = useState(false);
  const [currentValue, setCurrentValue] = useState(value);
  const inputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    setCurrentValue(value);
  }, [value]);

  useEffect(() => {
    if (isEditing) {
      inputRef.current?.focus();
      inputRef.current?.select();
    }
  }, [isEditing]);

  const handleBlur = () => {
    setIsEditing(false);
    onValueChange(currentValue);
  };

  const handleKeyDown = (e: React.KeyboardEvent<HTMLInputElement>) => {
    if (e.key === "Enter") {
      handleBlur();
    } else if (e.key === "Escape") {
      setCurrentValue(value);
      setIsEditing(false);
    }
  };

  if (isEditing) {
    return (
      <input
        ref={inputRef}
        type="text"
        value={currentValue}
        onChange={(e) => setCurrentValue(e.target.value)}
        onBlur={handleBlur}
        onKeyDown={handleKeyDown}
        className={`bg-transparent border-b-2 border-gray-600 focus:outline-none focus:border-blue-500 w-full p-1 ${
          inputClassName || className
        }`}
      />
    );
  }

  return (
    <div
      onClick={() => setIsEditing(true)}
      className={`cursor-pointer rounded min-h-[1em] transition-colors duration-200 hover:bg-white/10 p-1 ${className}`}
    >
      {currentValue || (
        <span className="text-gray-500">Click to edit</span>
      )}
    </div>
  );
};

export default InlineEdit;
