// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Builder Bridge BR contributors

import { ProjectTreeItem } from "../views/projectTreeItem";
import { RadProjectFileInfo } from "./projectInfo";

export interface FindHeaderForCppResult{
    path: string;
    item?: RadProjectFileInfo
}

export interface BuildLeafItemsResult {
    item: ProjectTreeItem;
    virtualFolder?: string;
}