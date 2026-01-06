"use client";
import React, { useState, useRef, useEffect } from "react";

interface InlineEditProps {
  value: string;
  onValueChange: (newValue: string) => void;
  className?: string;
  inputClassName?: string;
  isTextarea?: boolean;
}

const InlineEdit: React.FC<InlineEditProps> = ({
  value,
  onValueChange,
  className,
  inputClassName,
  isTextarea = false,
}) => {
  const [isEditing, setIsEditing] = useState(false);
  const [currentValue, setCurrentValue] = useState(value);
  const inputRef = useRef<HTMLInputElement | HTMLTextAreaElement>(null);

  useEffect(() => {
    setCurrentValue(value);
  }, [value]);

  useEffect(() => {
    if (isEditing) {
      inputRef.current?.focus();
     if(inputRef.current) {
        (inputRef.current as any).select();
     }
    }
  }, [isEditing]);

  const handleBlur = () => {
    setIsEditing(false);
    onValueChange(currentValue);
  };

  const handleKeyDown = (
    e: React.KeyboardEvent<HTMLInputElement | HTMLTextAreaElement>
  ) => {
    if (isTextarea) {
      if ((e.metaKey || e.ctrlKey) && e.key === "Enter") {
        handleBlur();
      }
    } else {
      if (e.key === "Enter") {
        handleBlur();
      } else if (e.key === "Escape") {
        setCurrentValue(value);
        setIsEditing(false);
      }
    }
  };

  if (isEditing) {
    const commonProps = {
      ref: inputRef as any,
      value: currentValue,
      onChange: (e: any) => setCurrentValue(e.target.value),
      onBlur: handleBlur,
      onKeyDown: handleKeyDown,
      className: `bg-transparent border-b-2 border-gray-600 focus:outline-none focus:border-blue-500 w-full p-1 ${
        inputClassName || className
      }`,
    };

    return isTextarea ? (
      <textarea {...commonProps} rows={4} />
    ) : (
      <input type="text" {...commonProps} />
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
