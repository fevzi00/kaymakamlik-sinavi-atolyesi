import { acts, elements } from './administrative-acts.ts';
import { services, police, liability } from './public-activity.ts';
import { property, personnel } from './property-personnel.ts';
import { rightsConcepts, rightsProtection } from './human-rights.ts';
import { local, organization } from './local-organization.ts';
import { reforms, principles } from './republic.ts';
import { turkeyEconomy } from './turkey-economy.ts';
import { judicialReview } from './administrative-review.ts';
import { examPractice } from './exam-practice.ts';
export const sourceExpansionSpecs = [acts,elements,services,police,liability,property,personnel,
 organization,judicialReview,rightsConcepts,rightsProtection,local,reforms,principles,turkeyEconomy].map(spec=>{
 const key=spec.id.replace('pdf-20261013-','');
 return {...spec,rows:{...spec.rows,quiz:[...spec.rows.quiz,...examPractice[key]]}};
});
