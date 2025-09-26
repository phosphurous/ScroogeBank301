import Card from './Card'

export default function TransactionSummaryCard({data}: {data: Number}) {
    return (
        <Card>
            <div>
                <div className='text-sm text-gray-400'>Total Balance</div>
                <div className='text-2xl font-semibold text-gray-800'>{data.toString()}</div>
            </div>
        </Card>
    )
}