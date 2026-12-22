import { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { ApiResponse } from '../../utils/ApiResponse';
import { commonService } from '../../services/Common/common.service';

// Accepts a single number or array of numbers from request body
function parseIds(value: number | number[] | string): number | number[] {
    if (Array.isArray(value)) return value.map(Number);
    if (typeof value === 'string') {
        const parts = value.split(',').map(v => Number(v.trim()));
        return parts.length === 1 ? parts[0] : parts;
    }
    return Number(value);
}

export const commonController = {

    getCityByState: asyncHandler(async (req: Request, res: Response) => {
        const cities = await commonService.getCityByState(parseIds(req.body.stateid));
        ApiResponse.ok(res, cities, 'Cities fetched');
    }),

    getAreaByCity: asyncHandler(async (req: Request, res: Response) => {
        const areas = await commonService.getAreaByCity(parseIds(req.body.cityid));
        ApiResponse.ok(res, areas, 'Areas fetched');
    }),

    getSubCategoryByCategory: asyncHandler(async (req: Request, res: Response) => {
        const result = await commonService.getSubCategoryByCategory(parseIds(req.body.categoryid));
        ApiResponse.ok(res, result, 'SubCategories fetched');
    }),

    getMetadataByTypeCode: asyncHandler(async (req: Request, res: Response) => {
        const { typecode } = req.body;
        const result = await commonService.getMetadataByTypeCode(typecode);
        ApiResponse.ok(res, result, 'Metadata fetched');
    }),

};
