function saveResults(p, name, values, columns)
    % Write a readable CSV with named columns.
    data = array2table(values, 'VariableNames', columns);

    writetable(data, fullfile(p.results, [name '.csv']));
end
