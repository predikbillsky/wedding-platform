import type { ButtonHTMLAttributes } from "react";

type Props = ButtonHTMLAttributes<HTMLButtonElement> & { variant?: "solid" | "ghost" };

export function Button({ variant = "solid", className = "", ...rest }: Props) {
  return <button className={`btn ${variant === "ghost" ? "btn--ghost" : ""} ${className}`} {...rest} />;
}
