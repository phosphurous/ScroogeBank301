type ButtonProps = {
  text: string;
  className?: string;
};

export default function Button({ text, className }: ButtonProps) {
  return (
    <button className={`whitespace-nowrap bg-theme-500 text-white text-base px-4 py-2 rounded hover:bg-theme-800 ${className}`}>
      <p>{text}</p>
    </button>
  );
}
