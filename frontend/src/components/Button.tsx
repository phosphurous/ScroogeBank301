import { classNames } from "../utils/helper";

type ButtonProps = {
  children: React.ReactNode;
  className?: string;
  type?: "primary" | "secondary";
  htmlType?: "button" | "submit" | "reset";
  onClick?: () => void;
};

export default function Button({
  children,
  className,
  onClick,
  htmlType = "button",
  type = "primary",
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
      {children}
    </button>
  );
}
