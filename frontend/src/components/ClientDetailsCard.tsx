import Card from "./Card";

export type ClientDetailsProps = {
    data: {
        firstName?: string;
        lastName?: string;
        // dateOfBirth: Date;
        dateOfBirth?: string;
        gender?: string;
        email?: string;
        phoneNo?: string;
        address?: string;
        city?: string;
        state?: string;
        country?: string;
        postalCode?: string;
    };
    className?: string;
};

const fields: Array<{label: string; key: keyof ClientDetailsProps["data"]}> = [
    {label: "First Name", key: "firstName"},
    {label: "Phone Number", key: "phoneNo"},
    {label: "Country", key: "country"},

    {label: "Last Name", key: "lastName"},
    {label: "City", key: "city"},
    {label: "Address", key: "address"},

    {label: "Email", key: "email"},
    {label: "State", key: "state"},
    {label: "Postal Code", key: "postalCode"},
];

const formatField = (v: string) => (v && v.trim().length ? v : "-")

export default function ClientDetails({data, className}: ClientDetailsProps) {
    return(
        <Card className={className}>
            <dl className="grid grid-cols-1 gap-x-8 gap-y-4 sm:grid-cols-2 lg:grid-cols-3">
                {fields.map(f => (
                    <div className="flex flex-col">
                        <dt className="text-sm font-bold text-gray-800">{f.label}</dt>
                        <dd className="text-sm text-gray-900 truncate">
                            {formatField(data[f.key] as string)}
                        </dd>
                    </div>
                ))}
            </dl>
        </Card>
    )
}