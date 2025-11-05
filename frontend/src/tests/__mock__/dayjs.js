// Source - https://stackoverflow.com/questions/62898345/how-to-mock-dayjs-chained-methods
// Posted by Teneff
// Retrieved 05/11/2025, License - CC-BY-SA 4.0

const mock = jest.genMockFromModule('dayjs');

const dayjs = jest.requireActual("dayjs");
const utc = jest.requireActual('dayjs/plugin/utc')
dayjs.extend(utc);

mock.utc = jest.fn().mockReturnValue(dayjs.utc(new Date('1995-12-17T03:24:00')))

module.exports = mock;
