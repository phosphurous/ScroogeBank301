import { classNames } from "../utils/helper";

type ButtonProps = {
  children: React.ReactNode;
  className?: string;
  type?: "primary" | "secondary";
  htmlType?: "button" | "submit" | "reset";
  onClick?: () => void;
  loading?: boolean;
};

export default function Button({
  children,
  className,
  onClick,
  htmlType = "button",
  type = "primary",
  loading = false,
}: ButtonProps) {
  return (
    <button
      className={classNames(
        type == "primary" ? "bg-theme-500 text-white hover:bg-theme-800" : "bg-[#f5f5f5] outline-[#eeeeee] text-black",
        "cursor-pointer whitespace-nowrap text-base font-medium px-4 py-2 rounded-lg",
        className || ""
      )}
      type={htmlType}
      onClick={onClick}
    >
      {loading && (
        <svg
          className="animate-spin h-4 w-4 text-current"
          xmlns="http://www.w3.org/2000/svg"
          fill="none"
          viewBox="0 0 24 24"
        >
          <circle
            className="opacity-25"
            cx="12"
            cy="12"
            r="10"
            stroke="currentColor"
            strokeWidth="4"
          ></circle>
          <path
            className="opacity-75"
            fill="currentColor"
            d="M4 12a8 8 0 018-8v4a4 4 0 00-4 4H4z"
          ></path>
        </svg>
      )}
      {children}
    </button>
  );
}
