import { prisma } from "../../config/db";

export const commonService = {

    async getCityByState(stateid: number | number[]) {
        return prisma.city.findMany({
            where: {
                stateid: Array.isArray(stateid) ? { in: stateid } : stateid,
                status: 1,
            },
            select: { cityid: true, cityname: true, citycode: true },
            orderBy: { cityname: 'asc' },
        });
    },

    async getAreaByCity(cityid: number | number[]) {
        return prisma.area.findMany({
            where: {
                cityid: Array.isArray(cityid) ? { in: cityid } : cityid,
                status: 1,
            },
            select: { areaid: true, areaname: true, pincode: true },
            orderBy: { areaname: 'asc' },
        });
    },

    async getSubCategoryByCategory(categoryid: number | number[]) {
        const ids = Array.isArray(categoryid)
            ? categoryid.map(BigInt)
            : [BigInt(categoryid)];

        return prisma.subcategorys.findMany({
            where: {
                categoryid: { in: ids },
                status: 1,
            },
            select: { subcategoryid: true, subcategoryname: true, categoryid: true },
            orderBy: { subcategoryname: 'asc' },
        });
    },

    async getMetadataByTypeCode(typecode: string) {
        return prisma.metadata.findMany({
            where: {
                metatypecode: typecode,
                status: 1,
            },
            select: { metasubid: true, metasubcode: true, metasubdescription: true },
            orderBy: { metasubdescription: 'asc' },
        });
    },

};
