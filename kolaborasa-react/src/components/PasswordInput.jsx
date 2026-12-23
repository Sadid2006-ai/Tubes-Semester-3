import React, { useState } from "react";
import { Eye, EyeOff, Lock } from "lucide-react";

export default function PasswordInput({
  id,
  value,
  onChange,
  placeholder,
  autoComplete,
  hasError,
}) {
  const [visible, setVisible] = useState(false);

  return (
    <div className={`auth-input ${hasError ? "auth-input--error" : ""}`}>
      <Lock size={18} className="auth-input__icon" />
      <input
        id={id}
        type={visible ? "text" : "password"}
        value={value}
        onChange={onChange}
        placeholder={placeholder}
        autoComplete={autoComplete}
      />
      <button
        type="button"
        className="auth-input__toggle"
        aria-label={visible ? "Sembunyikan password" : "Tampilkan password"}
        onClick={() => setVisible((v) => !v)}
      >
        {visible ? <EyeOff size={18} /> : <Eye size={18} />}
      </button>
    </div>
  );
}
