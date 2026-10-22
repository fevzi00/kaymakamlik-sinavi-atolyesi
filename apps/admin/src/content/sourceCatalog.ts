import { sourceExpansionSpecs } from './source-expansion/index.ts';
import { secondScopeSpecs } from './scope-expansion-02/index.ts';
import { thirdScopeSpecs } from './scope-expansion-03/index.ts';
import { fourthScopeSpecs } from './scope-expansion-04/index.ts';
import { finalBatchSpecs } from './final-batch/index.ts';

/** Additive catalog. Importing never installs, approves or mutates a library. */
export const preparedSourceSpecs = [...sourceExpansionSpecs,...secondScopeSpecs,...thirdScopeSpecs,...fourthScopeSpecs,...finalBatchSpecs];
