// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/components/Product/SpecificationTable.jsx
// DESCRIPTION: UI component parsing and rendering JSON attributes dynamically
// ============================================================================

import React from 'react';

const SpecificationTable = ({ attributes }) => {
    // Return early if no JSON parameters are available
    if (!attributes) {
        return (
            <div class="text-secondary fs-7 py-3">
                No technical specifications are available for this product item.
            </div>
        );
    }

    let parsed = {};
    
    // Evaluate if attributes has been pre-parsed by Node, or if it is a raw JSON string
    if (typeof attributes === 'string') {
        try {
            parsed = JSON.parse(attributes);
        } catch (e) {
            console.error('Failed to parse raw JSONAttributes string: ', e);
        }
    } else {
        parsed = attributes;
    }

    const keys = Object.keys(parsed);

    if (keys.length === 0) {
        return <div class="text-secondary fs-7 py-3">No attributes loaded.</div>;
    }

    return (
        <div class="table-responsive rounded-3 overflow-hidden border border-secondary border-opacity-10 card-glass p-3 mt-3 animate-fade-in">
            <h5 class="fw-bold mb-3 text-gradient">Product Specifications</h5>
            <table class="table table-dark-custom mb-0">
                <thead>
                    <tr>
                        <th class="border-0">Feature Attribute</th>
                        <th class="border-0">Value / Parameter</th>
                    </tr>
                </thead>
                <tbody>
                    {keys.map((key) => (
                        <tr key={key}>
                            <td class="text-secondary fw-medium text-capitalize">{key.replace('_', ' ')}</td>
                            <td class="text-light">{parsed[key].toString()}</td>
                        </tr>
                    ))}
                </tbody>
            </table>
        </div>
    );
};

export default SpecificationTable;
