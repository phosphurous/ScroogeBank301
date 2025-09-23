type CardProps = {
  children: React.ReactNode;
  className?: string;
};

export default function Card({ children, className }: CardProps) {
  return <div className={`bg-white shadow-lg p-8 rounded-xl ${className}`}>{children}</div>;
}
